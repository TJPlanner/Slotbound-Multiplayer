const assert = require("node:assert/strict");
const { readFileSync, readdirSync, statSync } = require("node:fs");
const { createHash } = require("node:crypto");
const { spawnSync } = require("node:child_process");
const { runInNewContext } = require("node:vm");
const { createServer } = require("node:http");
const { join } = require("node:path");
const { test } = require("node:test");
const { gzipSync, gunzipSync } = require("node:zlib");
const { chromium } = require("playwright");

const { serve, output, startBrowserFixture } = require("./web_test_server.cjs");

function canonicalJson(value) {
  if (value === null || typeof value !== "object") return JSON.stringify(value);
  if (Array.isArray(value)) return `[${value.map(canonicalJson).join(",")}]`;
  return `{${Object.keys(value).sort().map((key) => `${JSON.stringify(key)}:${canonicalJson(value[key])}`).join(",")}}`;
}

test("wave-start checkpoint", { timeout: 240000 }, async (t) => {
  const { browser, url } = await startBrowserFixture(t);
  const page = await browser.newPage({ viewport: { width: 1440, height: 940 } });
  const errors = [];
  page.on("pageerror", (error) => errors.push(error.message));
  page.on("console", (message) => {
    if (message.text().startsWith("SLOTBOUND_")) t.diagnostic(message.text());
    if (message.type() === "error" || message.text().startsWith("SLOTBOUND_WEB_ERROR")) errors.push(message.text());
  });
  const signal = (prefix) => page.waitForEvent("console", {
    predicate: (message) => message.text().startsWith(prefix) || message.text().startsWith("SLOTBOUND_WEB_ERROR"),
    timeout: 210000,
  }).then((message) => {
    assert.ok(message.text().startsWith(prefix), message.text());
    return message.text();
  });
  const ready = signal("SLOTBOUND_WEB_GUIDED_PLAY ");
  await page.goto(url);
  await ready;
  const first = signal("SLOTBOUND_WAVE_BOUNDARY_OK 1");
  const transition = signal("SLOTBOUND_WAVE_TRANSITION_OK");
  transition.catch(() => {});
  await page.frameLocator("iframe").locator("#canvas").click({ position: { x: 10, y: 10 } });
  await page.keyboard.press("F7");
  await first;
  await transition;
  assert.deepEqual(errors, []);
});

test("native checkpoint round trip", { timeout: 240000 }, async (t) => {
  const { browser, url } = await startBrowserFixture(t);
  const page = await browser.newPage({ viewport: { width: 1440, height: 940 } });
  const errors = [];
  let precision;
  page.on("pageerror", (error) => errors.push(error.message));
  page.on("console", (message) => {
    if (message.text().startsWith("SLOTBOUND_WEB_CHECKPOINT_PRECISION ")) precision = message.text();
    if (process.env.SLOTBOUND_WEB_DEBUG && message.text().startsWith("SLOTBOUND_")
        && !message.text().startsWith("SLOTBOUND_WEB_CHECKPOINT_DATA ")) t.diagnostic(message.text());
    if (message.type() === "error" || message.text().startsWith("SLOTBOUND_WEB_ERROR")) errors.push(message.text());
  });
  const signal = (prefix) => page.waitForEvent("console", {
    predicate: (message) => message.text().startsWith(prefix) || message.text().startsWith("SLOTBOUND_WEB_ERROR"),
    timeout: 210000,
  }).then((message) => {
    assert.ok(message.text().startsWith(prefix), message.text());
    return message.text();
  });
  const ready = signal("SLOTBOUND_WEB_GUIDED_PLAY ");
  await page.goto(url);
  await ready;
  const data = signal("SLOTBOUND_WEB_CHECKPOINT_DATA ");
  const restored = signal("SLOTBOUND_WEB_CHECKPOINT_OK ");
  restored.catch(() => {});
  await page.frameLocator("iframe").locator("#canvas").click({ position: { x: 10, y: 10 } });
  await page.keyboard.press("F8");
  const encoded = (await data).split(" ")[1];
  assert.match(encoded, /^(?:[a-f0-9]{2})+$/);
  const bytes = Buffer.from(encoded, "hex");
  const source = bytes.toString("utf8");
  assert.deepEqual(Buffer.from(source, "utf8"), bytes, "save text must be valid UTF-8 for JSON");
  const payload = { lua: source };
  const summary = { level: 1, score: 0, playTimeSec: 0, milestones: [], leaderboards: [] };
  const checksum = createHash("sha256").update(canonicalJson({ summary, data: payload })).digest("hex");
  const envelope = { schemaVersion: 1, slotId: "auto", saveTime: Date.now(), checksum, summary, data: payload, baseRevision: 0 };
  const dataBytes = Buffer.byteLength(canonicalJson(payload));
  const envelopeBytes = Buffer.byteLength(canonicalJson(envelope));
  t.diagnostic(`${await restored}; native=${bytes.length} data=${dataBytes} envelope=${envelopeBytes} margin=${65536 - envelopeBytes} bytes`);
  t.diagnostic(precision || "precision comparison not observed");
  assert.ok(precision, "native precision comparison missing");
  assert.ok(envelopeBytes <= 65536, `representative envelope exceeds cap: ${envelopeBytes}`);
  assert.deepEqual(errors, []);
});

function fixtureEnvelope(data) {
  const summary = { level: 1, score: 0, playTimeSec: 0, milestones: [], leaderboards: [] };
  const checksum = createHash("sha256").update(canonicalJson({ summary, data })).digest("hex");
  return { schemaVersion: 1, slotId: "auto", saveTime: 1700000000000, checksum, summary, data, baseRevision: 0 };
}

function measureFixture(t, name, encoded) {
  assert.match(encoded, /^(?:[a-f0-9]{2})+$/);
  const bytes = Buffer.from(encoded, "hex");
  const source = bytes.toString("utf8");
  assert.deepEqual(Buffer.from(source, "utf8"), bytes);
  const size = Buffer.byteLength(canonicalJson(fixtureEnvelope({ lua: source })));
  let compression = "";
  if (size > 65536) {
    const gzip = gzipSync(bytes);
    assert.deepEqual(gunzipSync(gzip), bytes);
    const packed = Buffer.byteLength(canonicalJson(fixtureEnvelope({ gzipBase64: gzip.toString("base64") })));
    compression = ` gzipBase64Envelope=${packed} gzipMargin=${65536 - packed}`;
  }
  t.diagnostic(`${name}: native=${bytes.length} envelope=${size} margin=${65536 - size}${compression} bytes`);
}

async function browserFixture(page, t, name, hex) {
  const packed = await page.evaluate(async (source) => {
    const { encodeCheckpoint, decodeCheckpoint } = await import("/web_pas_codec.mjs");
    const bytes = Uint8Array.from(source.match(/../g), (pair) => parseInt(pair, 16));
    const data = await encodeCheckpoint(bytes);
    const restored = await decodeCheckpoint(data);
    if (restored.length !== bytes.length || !restored.every((byte, i) => byte === bytes[i])) {
      throw new Error("browser codec byte mismatch");
    }
    return data;
  }, hex);
  assert.equal(packed.codec, "gzip-base64-v1");
  const size = Buffer.byteLength(canonicalJson(fixtureEnvelope(packed)));
  t.diagnostic(`${name}: browser codec envelope=${size} margin=${65536 - size} bytes`);
}

test("late checkpoint envelope sizes", { timeout: 240000 }, async (t) => {
  const { browser, url } = await startBrowserFixture(t);
  const page = await browser.newPage({ viewport: { width: 1440, height: 940 } });
  const errors = [], fixtures = new Map();
  page.on("pageerror", (error) => errors.push(error.message));
  page.on("console", (message) => {
    const text = message.text();
    if (text.startsWith("SLOTBOUND_WEB_SIZE_DATA ")) {
      const [, name, data] = text.split(" ");
      assert.ok(!fixtures.has(name), `duplicate fixture ${name}`);
      fixtures.set(name, data);
    }
    if (message.type() === "error" || text.startsWith("SLOTBOUND_WEB_ERROR")) errors.push(text);
  });
  const signal = (prefix) => page.waitForEvent("console", {
    predicate: (message) => message.text().startsWith(prefix) || message.text().startsWith("SLOTBOUND_WEB_ERROR"),
    timeout: 210000,
  }).then((message) => {
    assert.ok(message.text().startsWith(prefix), message.text());
  });
  const ready = signal("SLOTBOUND_WEB_GUIDED_PLAY ");
  await page.goto(url);
  await ready;
  const done = signal("SLOTBOUND_WEB_SIZE_DONE");
  await page.frameLocator("iframe").locator("#canvas").click({ position: { x: 10, y: 10 } });
  await page.keyboard.press("F9");
  await done;
  assert.deepEqual([...fixtures.keys()].sort(), ["campaign", "endless", "stage6"]);
  for (const [name, data] of fixtures) {
    measureFixture(t, name, data);
    await browserFixture(page, t, name, data);
  }
  assert.deepEqual(errors, []);
});

test("browser checkpoint codec", { timeout: 120000 }, async (t) => {
  const { browser, url } = await startBrowserFixture(t);
  const page = await browser.newPage();
  await page.goto(`${url}/index.html`);
  const bomb = gzipSync(Buffer.alloc(48 * 1024 * 1024 + 1)).toString("base64");
  const result = await page.evaluate(async (oversizedGzip) => {
    const { encodeCheckpoint, decodeCheckpoint } = await import("/web_pas_codec.mjs");
    const valid = { codec: "gzip-base64-v1", payload: "AAAA" };
    const check = async (label, action) => {
      try { await action(); return `${label}:accepted`; }
      catch (error) { return `${label}:${error.message}`; }
    };
    const binary = new Uint8Array([0, 255, 128, 10, 0, 127]);
    const restored = await decodeCheckpoint(await encodeCheckpoint(binary));
    const results = [Array.from(restored).join(",")];
    const empty = await decodeCheckpoint(await encodeCheckpoint(new Uint8Array()));
    results.push(`empty:${empty.length}`);
    const random = crypto.getRandomValues(new Uint8Array(48000));
    const randomRestored = await decodeCheckpoint(await encodeCheckpoint(random));
    results.push(`chunks:${randomRestored.every((byte, i) => byte === random[i]) && randomRestored.length === random.length}`);
    results.push(await check("shape", () => decodeCheckpoint({ codec: valid.codec })));
    results.push(await check("version", () => decodeCheckpoint({ ...valid, codec: "gzip-base64-v2" })));
    for (const payload of ["!", "A===", "AB==", "AAAA\n", ""]) {
      results.push(await check("base64", () => decodeCheckpoint({ ...valid, payload })));
    }
    results.push(await check("gzip", () => decodeCheckpoint(valid)));
    results.push(await check("bytes", () => encodeCheckpoint("not bytes")));
    results.push(await check("encoded", () => decodeCheckpoint({ ...valid, payload: "A".repeat(65540) })));
    results.push(await check("encode size", () => encodeCheckpoint(crypto.getRandomValues(new Uint8Array(60000)))));
    results.push(await check("native", () => encodeCheckpoint(new Uint8Array(48 * 1024 * 1024 + 1))));
    results.push(await check("inflate", () => decodeCheckpoint({ ...valid, payload: oversizedGzip })));
    const compression = globalThis.CompressionStream, decompression = globalThis.DecompressionStream;
    try {
      globalThis.CompressionStream = undefined;
      results.push(await check("encode support", () => encodeCheckpoint(binary)));
      globalThis.DecompressionStream = undefined;
      results.push(await check("decode support", () => decodeCheckpoint(valid)));
    } finally {
      globalThis.CompressionStream = compression;
      globalThis.DecompressionStream = decompression;
    }
    return results;
  }, bomb);
  assert.deepEqual(result, [
    "0,255,128,10,0,127",
    "empty:0", "chunks:true", "shape:CHECKPOINT_INVALID_SHAPE", "version:CHECKPOINT_UNSUPPORTED_CODEC",
    ...Array(5).fill("base64:CHECKPOINT_INVALID_BASE64"), "gzip:CHECKPOINT_INVALID_GZIP",
    "bytes:CHECKPOINT_INVALID_BYTES", "encoded:CHECKPOINT_ENCODED_TOO_LARGE",
    "encode size:CHECKPOINT_ENCODED_TOO_LARGE", "native:CHECKPOINT_NATIVE_TOO_LARGE",
    "inflate:CHECKPOINT_NATIVE_TOO_LARGE", "encode support:CHECKPOINT_STREAM_UNSUPPORTED",
    "decode support:CHECKPOINT_STREAM_UNSUPPORTED",
  ]);
});

test("split stage assets preserve bytes and startup archive layout", () => {
  const dir = join(__dirname, "../dist", output);
  const names = readdirSync(join(dir, "stage-music"));
  assert.equal(names.length, 6);
  for (let stage = 1; stage <= 6; stage++) {
    const bytes = readFileSync(join(__dirname, `../project/src/audio/soundtrack/stage${stage}.mp3`));
    const hash = createHash("sha256").update(bytes).digest("hex");
    const name = `stage${stage}-${hash}.mp3`;
    assert.ok(names.includes(name));
    assert.deepEqual(readFileSync(join(dir, "stage-music", name)), bytes);
  }
  const script = "import sys,zipfile; z=zipfile.ZipFile(sys.argv[1]); assert all('src/audio/soundtrack/stage%d.mp3'%i not in z.namelist() for i in range(1,7)); assert 'src/audio/soundtrack/mainmenu.ogg' in z.namelist()";
  const check = spawnSync("python3", ["-c", script, join(dir, "game.data")], { encoding: "utf8" });
  assert.equal(check.status, 0, check.stderr);
  const total = (path) => statSync(path).isDirectory()
    ? readdirSync(path).reduce((sum, item) => sum + total(join(path, item)), 0)
    : statSync(path).size;
  assert.ok(total(dir) > statSync(join(dir, "game.data")).size);
});

test("stage bridge deduplicates, discards stale completions and retries failures", async () => {
  const requests = [];
  const writes = [];
  const logs = [];
  const module = { print: () => {}, FS_createDataFile: (...args) => writes.push(args) };
  const fetch = (url) => new Promise((resolve) => requests.push({ url, resolve }));
  const text = readFileSync(join(__dirname, "web_stage_music.js"), "utf8")
    .replace("__STAGE_ASSETS__", JSON.stringify(["s1", "s2", "s3", "s4", "s5", "s6"]));
  runInNewContext(text, { Module: module, fetch, console: { log: (msg) => logs.push(msg) }, Uint8Array });
  const select = (n) => module.print(`SLOTBOUND_STAGE_MUSIC_SELECT ${n} /save`);
  const tick = () => new Promise((resolve) => setImmediate(resolve));
  select(1); select(1);
  assert.equal(requests.length, 1);
  select(2);
  requests[0].resolve({ ok: true, arrayBuffer: async () => new ArrayBuffer(1) });
  requests[1].resolve({ ok: false, status: 503 });
  await tick();
  assert.equal(writes.length, 0);
  assert.ok(logs.some((msg) => msg.startsWith("SLOTBOUND_STAGE_MUSIC_FAILED 2")));
  select(2);
  assert.equal(requests.length, 3);
  requests[2].resolve({ ok: true, arrayBuffer: async () => new ArrayBuffer(2) });
  await tick();
  assert.equal(writes.length, 1);
  assert.equal(writes[0][1], "slotbound-stage2.mp3");
  select(3);
  module.print("SLOTBOUND_STAGE_MUSIC_CANCEL");
  select(3);
  assert.equal(requests.length, 4);
  requests[3].resolve({ ok: true, arrayBuffer: async () => new ArrayBuffer(3) });
  await tick();
  assert.equal(writes.length, 1);
  assert.equal(requests.length, 5);
  requests[4].resolve({ ok: true, arrayBuffer: async () => new ArrayBuffer(3) });
  await tick();
  assert.equal(writes[1][1], "slotbound-stage3.mp3");
});

test("normal solo root reaches menu without requesting stage music", { timeout: 90000 }, async (t) => {
  const requested = [];
  const server = createServer((request, response) => {
    requested.push(request.url);
    serve(request, response, "web-solo");
  });
  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
  t.after(() => server.close());
  const browser = await chromium.launch();
  t.after(() => browser.close());
  const page = await browser.newPage();
  const ready = page.waitForEvent("console", {
    predicate: (message) => message.text().startsWith("SLOTBOUND_WEB_MENU_READY "),
    timeout: 60000,
  });
  await page.goto(`http://127.0.0.1:${server.address().port}/index.html`);
  await ready;
  assert.deepEqual(requested.filter((path) => path.startsWith("/stage-music/")), []);
});

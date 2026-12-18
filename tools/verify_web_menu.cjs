const assert = require("node:assert/strict");
const { createReadStream, readFileSync, readdirSync, statSync } = require("node:fs");
const { createHash } = require("node:crypto");
const { spawnSync } = require("node:child_process");
const { runInNewContext } = require("node:vm");
const { createServer } = require("node:http");
const { join } = require("node:path");
const { test } = require("node:test");
const { gzipSync, gunzipSync } = require("node:zlib");
const { chromium } = require("playwright");

const soloSmoke = process.env.SLOTBOUND_WEB_SOLO_SMOKE === "1";
const startupSmoke = process.env.SLOTBOUND_WEB_PAS_STARTUP_SMOKE === "1";
const runtimeStartup = process.env.SLOTBOUND_WEB_PAS_RUNTIME === "1";
const output = runtimeStartup ? "web-solo-pas-runtime" : startupSmoke ? "web-solo-pas-startup-smoke" : soloSmoke ? "web-solo-smoke" : "web-menu";
const assets = {
  "/index.html": "text/html",
  "/game.js": "text/javascript",
  "/game.data": "application/octet-stream",
  "/love.js": "text/javascript",
  "/love.wasm": "application/wasm",
  "/icon.png": "image/png",
  "/theme/love.css": "text/css",
  "/theme/bg.png": "image/png",
};

function serve(request, response, directory = output) {
  if (!runtimeStartup && request.url === "/web_pas_codec.mjs") {
    response.writeHead(200, { "Content-Type": "text/javascript" });
    createReadStream(join(__dirname, "web_pas_codec.mjs")).pipe(response);
    return;
  }
  if (request.url === "/") {
    const port = request.socket.localPort;
    response.writeHead(200, { "Content-Type": "text/html" });
    if (runtimeStartup) {
      response.end(`<link rel="icon" href="data:,"><iframe title="Slotbound" width="1360" height="900" sandbox="allow-scripts allow-same-origin" referrerpolicy="no-referrer"></iframe>
        <script type="module">
        import { RuntimeHostBridge } from "/sdk/host.js";
        const frame = document.querySelector("iframe");
        window.readyCount = 0; window.readCount = 0; window.writeCount = 0; window.mode = ""; window.hostWrites = []; window.hostCompleted = [];
        window.addEventListener("message", event => {
          if (event.source === frame.contentWindow && event.data?.type === "RANDSEED_RUNTIME_REQUEST"
              && ["storage.saveProgress", "storage.flush"].includes(event.data.method)) window.writeCount++;
        });
        const bridge = new RuntimeHostBridge({ frame, gameId: "test-slotbound",
          runtimeOrigin: "http://localhost:${port}", initialState: { sound: { muted: false } },
          capabilities: window.caseData.denied ? [] : ["storage.getProgress", ...(window.caseData.write && !window.caseData.noWrite ? ["storage.saveProgress"] : [])],
          onReadinessModeChange: mode => { window.mode = mode; },
          onGameReady: () => { window.readyCount++; },
          onStorageRequest: async (method, payload) => {
            if (method === "storage.saveProgress") {
              window.hostWrites.push(payload);
              const index = window.hostWrites.length;
              await new Promise(resolve => { window["releaseWrite" + index] = resolve; });
              window.hostCompleted.push(index);
              if (window.caseData.writeFailure && index === 1) throw new Error("write failed");
              return { status: index === 1 ? "queued" : "synced" };
            }
            if (method !== "storage.getProgress") throw new Error("unexpected storage request");
            window.readCount++;
            console.log("SLOTBOUND_PAS_HOST_READ " + window.readCount);
            await new Promise(resolve => { window.releaseRead = resolve; });
            if (window.caseData.failed) throw new Error("read failed");
            console.log("SLOTBOUND_PAS_HOST_RESPONSE " + window.readCount + " " + (window.readCount === 1 ? "initial" : "retry"));
            return window.readCount === 1 ? window.caseData.saved : window.caseData.retrySaved;
          },
        });
        window.notifyConflict = () => bridge.notifyProgressSync({ slotId: "auto", status: "conflict" });
        window.notifySyncError = () => bridge.notifyProgressSync({ slotId: "auto", status: "error" });
        bridge.start(); frame.src = "http://localhost:${port}/index.html";
        </script>`);
      return;
    }
    response.end(`<link rel="icon" href="data:,"><iframe title="Slotbound" width="1360" height="900" sandbox="allow-scripts allow-same-origin" src="http://localhost:${port}/index.html"></iframe>`);
    return;
  }
  if (runtimeStartup && request.url === "/index.html") {
    const html = readFileSync(join(__dirname, "../dist", directory, "index.html"), "utf8");
    const meta = `<meta name="randseed-game-id" content="test-slotbound"><meta name="randseed-host-origin" content="http://127.0.0.1:${request.socket.localPort}">`;
    response.writeHead(200, { "Content-Type": "text/html" }).end(html.replace("<head>", `<head>${meta}`));
    return;
  }
  const type = assets[request.url] || ((soloSmoke || startupSmoke || runtimeStartup) && /^\/stage-music\/stage[1-6]-[a-f0-9]{64}\.mp3$/.test(request.url) ? "audio/mpeg" : null)
    || ((soloSmoke || startupSmoke || runtimeStartup) && request.url === "/web_stage_music.js" ? "text/javascript" : null)
    || (runtimeStartup && /^\/sdk\/(?:[a-zA-Z0-9]+\/)*[a-zA-Z0-9]+\.js$/.test(request.url) ? "text/javascript" : null)
    || (runtimeStartup && /^\/web_pas_(?:runtime_startup|storage|codec)\.mjs$/.test(request.url) ? "text/javascript" : null)
    || (startupSmoke && request.url === "/web_pas_startup_smoke.js" ? "text/javascript" : null);
  if (!type) {
    response.writeHead(404).end();
    return;
  }
  const file = createReadStream(join(__dirname, "../dist", directory, request.url));
  file.once("error", (error) => response.writeHead(error.code === "ENOENT" ? 404 : 500).end());
  file.once("open", () => file.pipe(response.writeHead(200, { "Content-Type": type })));
}

async function canvasPosition(canvas, message) {
  const [, x, y] = message.split(" ").map(Number);
  return canvas.evaluate((element, [x, y]) => ({
    x: x * element.clientWidth / element.width,
    y: y * element.clientHeight / element.height,
  }), [x, y]);
}

async function guidedEntry(page, canvas, signal, url, beforeSelection = () => {}) {
  const [play] = await Promise.all([signal("SLOTBOUND_WEB_GUIDED_PLAY ", 45000), page.goto(url)]);
  assert.equal(await canvas.evaluate(() => globalThis.crossOriginIsolated), false);
  async function clickAndWait(current, next, timeout = 30000) {
    const position = await canvasPosition(canvas, current);
    const [message] = await Promise.all([signal(next, timeout), canvas.click({ position })]);
    return message;
  }
  const campaign = await clickAndWait(play, "SLOTBOUND_WEB_GUIDED_CAMPAIGN ");
  const stage = await clickAndWait(campaign, "SLOTBOUND_WEB_GUIDED_STAGE ");
  const difficulty = await clickAndWait(stage, "SLOTBOUND_WEB_GUIDED_DIFFICULTY ");
  beforeSelection();
  const prompt = await clickAndWait(difficulty, "SLOTBOUND_WEB_GUIDED_PROMPT ", 90000);
  return prompt;
}

async function dragGuided(page, canvas, signal, message, name) {
  const [, fx, fy, tx, ty] = message.split(" ").map(Number);
  const from = await canvasPosition(canvas, `position ${fx} ${fy}`);
  const to = await canvasPosition(canvas, `position ${tx} ${ty}`);
  const box = await canvas.boundingBox();
  assert.ok(box, "canvas is not visible");
  async function acknowledge(stage, action) {
    const observed = signal(`SLOTBOUND_WEB_DRAG_${stage} ${name}`, 60000);
    await action();
    await observed;
  }
  await acknowledge("HOVER", async () => {
    // Chromium can suppress a move to the current coordinate.
    await page.mouse.move(box.x + 10, box.y + 10);
    await page.mouse.move(box.x + from.x, box.y + from.y);
  });
  await acknowledge("PRESS", () => page.mouse.down());
  await acknowledge("MOVE", () => page.mouse.move(box.x + to.x, box.y + to.y, { steps: 20 }));
  await acknowledge("RELEASE", () => page.mouse.up());
}

async function guidedEarly(page, canvas, signal, prompt) {
  const spin1 = signal("SLOTBOUND_WEB_EARLY_SPIN1", 30000);
  await click(canvas, prompt);
  await spin1;
  const win1 = signal("SLOTBOUND_WEB_EARLY_WIN1 ", 90000);
  await page.keyboard.press("Space");
  assert.equal(await win1, "SLOTBOUND_WEB_EARLY_WIN1 Archer");
  const spin2 = signal("SLOTBOUND_WEB_EARLY_SPIN2", 30000);
  await canvas.click({ position: { x: 10, y: 10 } });
  await spin2;
  const win2 = signal("SLOTBOUND_WEB_EARLY_WIN2 ", 90000);
  await page.keyboard.press("Space");
  assert.equal(await win2, "SLOTBOUND_WEB_EARLY_WIN2 Warrior");
  const hover = signal("SLOTBOUND_WEB_EARLY_HOVER ", 30000);
  await canvas.click({ position: { x: 10, y: 10 } });
  const move1 = signal("SLOTBOUND_WEB_EARLY_MOVE_ARCHER ", 30000);
  await canvas.hover({ position: await canvasPosition(canvas, await hover) });
  const move2 = signal("SLOTBOUND_WEB_EARLY_MOVE_WARRIOR ", 90000);
  await dragGuided(page, canvas, signal, await move1, "archer");
  const ready = signal("SLOTBOUND_WEB_EARLY_READY ", 90000);
  await dragGuided(page, canvas, signal, await move2, "warrior");
  return ready;
}

async function guidedBattle(page, canvas, signal, ready) {
  const victory = signal("SLOTBOUND_WEB_GUIDED_VICTORY ", 180000);
  await click(canvas, ready);
  assert.equal(await victory, "SLOTBOUND_WEB_GUIDED_VICTORY wave1");
  const rewardSpin = signal("SLOTBOUND_WEB_GUIDED_REWARD_SPIN", 90000);
  await canvas.click({ position: { x: 10, y: 10 } });
  await rewardSpin;
  const moreSpin = signal("SLOTBOUND_WEB_GUIDED_MORE_SPIN ", 120000);
  await page.keyboard.press("Space");
  assert.equal(await moreSpin, "SLOTBOUND_WEB_GUIDED_MORE_SPIN Spearman");
  const nudge = signal("SLOTBOUND_WEB_GUIDED_NUDGE ", 120000);
  await page.keyboard.press("Space");
  const win = signal("SLOTBOUND_WEB_GUIDED_NUDGE_WIN ", 120000);
  await click(canvas, await nudge);
  assert.equal(await win, "SLOTBOUND_WEB_GUIDED_NUDGE_WIN Warrior");
  const absorb = signal("SLOTBOUND_WEB_GUIDED_ABSORB ", 90000);
  await canvas.click({ position: { x: 10, y: 10 } });
  const absorbPosition = await canvasPosition(canvas, await absorb);
  const hovered = signal("SLOTBOUND_WEB_GUIDED_ABSORB_HOVER", 60000);
  await canvas.hover({ position: absorbPosition });
  await hovered;
  const drag = signal("SLOTBOUND_WEB_GUIDED_ABSORB_DRAG ", 90000);
  await canvas.click({ position: absorbPosition });
  assert.equal(await drag, "SLOTBOUND_WEB_GUIDED_ABSORB_DRAG Archer Warrior Spearman");
}

async function traitAndWaveFixture(page, canvas, signal) {
  const drag = await signal("SLOTBOUND_WEB_ABSORB_DRAG ", 90000);
  const [, vx, vy, ax, ay] = drag.split(" ").map(Number);
  const from = await canvasPosition(canvas, `position ${vx} ${vy}`);
  const to = await canvasPosition(canvas, `position ${ax} ${ay}`);
  const box = await canvas.boundingBox();
  assert.ok(box, "canvas is not visible");
  await page.mouse.move(box.x + from.x, box.y + from.y);
  await page.waitForTimeout(300);
  await page.mouse.down();
  await page.mouse.move(box.x + to.x, box.y + to.y, { steps: 20 });
  await page.waitForTimeout(300);
  const modal = signal("SLOTBOUND_WEB_ABSORB_CONFIRM ", 30000);
  await page.mouse.up();
  const confirm = await modal;
  await Promise.all([
    signal("SLOTBOUND_WEB_ABSORB_INSPECT", 30000),
    canvasPosition(canvas, confirm).then((position) => canvas.click({ position })),
  ]);
  const archer = await signal("SLOTBOUND_WEB_TRAIT_ARCHER ", 90000);
  const position = await canvasPosition(canvas, archer);
  const [icon] = await Promise.all([
    signal("SLOTBOUND_WEB_TRAIT_ICON ", 30000),
    signal("SLOTBOUND_WEB_TRAIT_ARCHER_PINNED"),
    canvas.click({ position }),
  ]);
  const completed = signal("SLOTBOUND_WEB_TRAIT_COMPLETE", 30000);
  const [pause] = await Promise.all([
    signal("SLOTBOUND_WEB_PAUSE_BUTTON ", 110000),
    completed,
    canvasPosition(canvas, icon).then((position) => canvas.hover({ position })),
  ]);
  return pause;
}

async function click(canvas, message, hover = false) {
  const position = await canvasPosition(canvas, message);
  if (hover) {
    await canvas.hover({ position });
    await canvas.page().waitForTimeout(200);
  }
  await canvas.click({ position });
}

async function retrySelection(page, canvas, difficulty) {
  const next = () => page.waitForEvent("console", {
    predicate: (message) => /^(SLOTBOUND_WEB_RETRY_CONFIRM |SLOTBOUND_WEB_RETRY_MACHINE |SLOTBOUND_STAGE_MUSIC_SELECT 1 )/.test(message.text()),
    timeout: 90000,
  });
  let observed = next();
  await click(canvas, difficulty);
  while (true) {
    const message = (await observed).text();
    if (message.startsWith("SLOTBOUND_STAGE_MUSIC_SELECT")) return;
    observed = next();
    await click(canvas, message);
  }
}

async function pauseAndReturn(page, canvas, signal, pause) {
  const clock = signal("SLOTBOUND_WEB_PAUSED_CLOCK ", 60000);
  const continued = signal("SLOTBOUND_WEB_CONTINUE ", 90000);
  await click(canvas, pause);
  assert.match(await clock, /^SLOTBOUND_WEB_PAUSED_CLOCK \S+ updates=(?:[4-9]\d|\d{3,})$/);
  const continueButton = await continued;
  const resumed = signal("SLOTBOUND_WEB_RESUMED", 60000);
  const advanced = signal("SLOTBOUND_WEB_CLOCK_ADVANCED", 60000);
  const nextPause = signal("SLOTBOUND_WEB_PAUSE_BUTTON ", 90000);
  await click(canvas, continueButton, true);
  await resumed;
  await advanced;
  const battlePause = await nextPause;
  const toMenu = signal("SLOTBOUND_WEB_TO_MENU ", 30000);
  await click(canvas, battlePause);
  const locked = signal("SLOTBOUND_WEB_LOCKED_OK ", 30000);
  await click(canvas, await toMenu, true);
  const dismissed = signal("SLOTBOUND_WEB_LOCK_DISMISSED", 30000);
  await click(canvas, await locked);
  await dismissed;
  const escaped = signal("SLOTBOUND_WEB_ESCAPE_RESUMED");
  const settled = signal("SLOTBOUND_WEB_SOLO_SETTLED ", 110000);
  const betweenPause = signal("SLOTBOUND_WEB_PAUSE_BUTTON ", 110000);
  await page.keyboard.press("Escape");
  await escaped;
  assert.equal(await settled, "SLOTBOUND_WEB_SOLO_SETTLED victory");
  const betweenMenu = signal("SLOTBOUND_WEB_TO_MENU ", 30000);
  await click(canvas, await betweenPause);
  const cancel = signal("SLOTBOUND_WEB_CANCEL ", 30000);
  await click(canvas, await betweenMenu, true);
  const again = signal("SLOTBOUND_WEB_TO_MENU ", 30000);
  await click(canvas, await cancel);
  const confirm = signal("SLOTBOUND_WEB_CONFIRM ", 30000);
  await click(canvas, await again, true);
  const play = signal("SLOTBOUND_WEB_RETURNED_PLAY ", 30000);
  await click(canvas, await confirm);
  const interactive = signal("SLOTBOUND_WEB_RETURNED_INTERACTIVE", 30000);
  await click(canvas, await play);
  await interactive;
}

const scenario = soloSmoke
  ? "Slotbound enters the tutorial, inspects traits, pauses a wave and returns to an interactive menu"
  : "Slotbound opens and closes its actual settings menu in a cross-origin iframe";

if (runtimeStartup) test("RuntimeClient PAS startup", { timeout: 420000 }, async (t) => {
  const server = createServer((request, response) => serve(request, response));
  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
  t.after(() => server.close());
  const browser = await chromium.launch();
  t.after(() => browser.close());
  const native = 'return {["unlockedStages"]={[2]=true,},["runSaves"]={[2]={["version"]=1,["stage"]=2,["difficulty"]=1,["wave"]=3,["state"]={},},},}';
  const envelope = (text) => ({ slotId: "auto", schemaVersion: 1,
    data: { codec: "gzip-base64-v1", payload: gzipSync(Buffer.from(text)).toString("base64") } });
  const cases = [
    { name: "empty", saved: null, loaded: "unlock=false slot=false wave=0" },
    { name: "present", saved: envelope(native), loaded: "unlock=true slot=true wave=3" },
    { name: "denied", denied: true },
    { name: "read failure", failed: true },
    { name: "invalid native", saved: envelope("not a save"), retrySaved: envelope(native) },
    { name: "invalid codec", saved: { slotId: "auto", schemaVersion: 1, data: {} } },
  ];
  for (const item of cases.filter((entry) => !process.env.SLOTBOUND_RUNTIME_CASE || entry.name === process.env.SLOTBOUND_RUNTIME_CASE)) {
    const page = await browser.newPage({ viewport: { width: 1440, height: 940 } });
    page.setDefaultTimeout(20000);
    page.setDefaultNavigationTimeout(20000);
    await page.addInitScript((data) => {
      window.caseData = data;
      window.slotboundRuntimeTestObserver = true;
    }, item);
    const observations = [];
    page.on("console", (message) => observations.push(message.text()));
    page.on("pageerror", (error) => observations.push(`pageerror: ${error.message}`));
    page.on("requestfailed", (request) => observations.push(`requestfailed: ${request.url()}`));
    t.diagnostic(`${item.name}: starting`);
    await page.goto(`http://127.0.0.1:${server.address().port}`, { waitUntil: "domcontentloaded" });
    t.diagnostic(`${item.name}: host loaded`);
    try {
      await page.waitForFunction(() => window.mode === "game", null, { timeout: 10000 });
    } catch (error) {
      throw new Error(`${item.name}: connect failed; observations=${observations.join(" | ")}; ${error.message}`);
    }
    t.diagnostic(`${item.name}: connected`);
    if (!item.denied) {
      await page.waitForFunction(() => window.readCount === 1);
      await page.waitForTimeout(500);
      assert.equal(await page.evaluate(() => window.readyCount), 0, item.name);
      assert.ok(!observations.some(line => line.startsWith("SLOTBOUND_PAS_STARTUP_REQUEST")), item.name);
      await page.evaluate(() => window.releaseRead());
      t.diagnostic(`${item.name}: read released`);
    }
    if (item.loaded) {
      await page.waitForFunction(() => window.readyCount === 1, null, { timeout: 120000 });
      await page.waitForFunction(() => window.readyCount === 1);
      assert.ok(observations.includes(`SLOTBOUND_PAS_STARTUP_ACCEPTED ${item.name}`), item.name);
      assert.ok(observations.includes(`SLOTBOUND_PAS_STARTUP_LOADED ${item.loaded}`), item.name);
      assert.ok(observations.some(line => line.startsWith("SLOTBOUND_WEB_MENU_READY ")), item.name);
      await page.waitForTimeout(300);
      assert.equal(await page.evaluate(() => window.readyCount), 1, item.name);
    } else {
      const frame = page.frameLocator("iframe");
      const retry = frame.getByRole("button", { name: "Reload and retry" });
      await retry.waitFor({ timeout: 30000 });
      await page.waitForTimeout(300);
      assert.equal(await page.evaluate(() => window.readyCount), 0, item.name);
      assert.ok(!observations.some(line => line.startsWith("SLOTBOUND_WEB_MENU_READY ")), item.name);
      if (item.retrySaved) {
        assert.ok(observations.includes("SLOTBOUND_PAS_STARTUP_REJECTED"));
        assert.ok(observations.includes("SLOTBOUND_PAS_STARTUP_REASON native-parser"));
        assert.ok(!observations.some(line => line.startsWith("SLOTBOUND_WEB_ERROR")));
        await retry.click();
        await page.waitForFunction(() => window.readCount === 2, null, { timeout: 30000 });
        assert.equal(await page.evaluate(() => window.readyCount), 0);
        assert.equal(await page.evaluate(() => window.writeCount), 0);
        // Simulate the prior rejected document's observer surviving an IDBFS sync.
        // Seed only the test marker, not the native handoff or saved progress.
        const gameFrame = page.frames().find(candidate => candidate !== page.mainFrame());
        await gameFrame.evaluate(() => {
          let create;
          Object.defineProperty(Module, "FS_createDataFile", {
            configurable: true,
            set(fn) {
              create = function (directory, name, ...args) {
                if (name === "data" && directory.endsWith("/slotbound-pas-startup")) {
                  const parent = directory.replace(/\/slotbound-pas-startup$/, "");
                  try { Module.FS_unlink(`${parent}/slotbound-test-observer`); }
                  catch (error) { if (error.errno !== 44) throw error; }
                  fn(parent, "slotbound-test-observer", new Uint8Array(), true, true);
                  console.log("SLOTBOUND_PAS_HOST_OBSERVER preexisting");
                }
                return fn(directory, name, ...args);
              };
            },
            get() { return create; },
          });
        });
        await page.evaluate(() => window.releaseRead());
        try {
          await Promise.race([
            page.waitForFunction(() => window.readyCount === 1, null, { timeout: 120000 }),
            retry.waitFor({ timeout: 120000 }).then(() => { throw new Error("retry rejected"); }),
          ]);
          assert.equal(await page.evaluate(() => window.readyCount), 1);
        } catch (error) {
          const phase = await page.evaluate(() => ({ reads: window.readCount, ready: window.readyCount, mode: window.mode }));
          const safe = observations.filter((line) => /^(SLOTBOUND_PAS_STARTUP_|SLOTBOUND_PAS_HOST_|SLOTBOUND_WEB_MENU_READY)/.test(line));
          throw new Error(`retry after second read: ${JSON.stringify(phase)}; ${safe.slice(-20).join(" | ")}; ${error.message}`);
        }
        t.diagnostic(`retry signals: ${observations.filter(line => /^(SLOTBOUND_PAS_STARTUP_REASON|SLOTBOUND_PAS_HOST_)/.test(line)).join(" | ")}`);
        assert.ok(observations.includes("SLOTBOUND_PAS_STARTUP_ACCEPTED present"));
        assert.ok(observations.includes("SLOTBOUND_PAS_HOST_OBSERVER preexisting"));
        assert.ok(observations.includes("SLOTBOUND_PAS_STARTUP_LOADED unlock=true slot=true wave=3"));
        assert.equal(observations.filter(line => line === "SLOTBOUND_PAS_STARTUP_REJECTED").length, 1);
        assert.equal(observations.filter(line => line === "SLOTBOUND_PAS_STARTUP_ACCEPTED present").length, 1);
        assert.ok(observations.some(line => line.startsWith("SLOTBOUND_WEB_MENU_READY ")));
        await page.waitForTimeout(300);
        assert.equal(await page.evaluate(() => window.readyCount), 1);
      }
    }
    assert.equal(await page.evaluate(() => window.writeCount), 0, item.name);
    await page.close();
    t.diagnostic(`${item.name}: completed`);
  }
});

async function waitForObserved(page, observed, prefix, timeout = 120000) {
  if (observed.some((line) => line.startsWith(prefix))) return;
  await page.waitForEvent("console", {
    predicate: (message) => message.text().startsWith(prefix),
    timeout,
  });
}

async function verifyHostCheckpoint(page, frame, observed, index) {
  const envelope = await page.evaluate((i) => window.hostWrites[i], index);
  assert.equal(envelope.slotId, "auto");
  assert.equal(envelope.schemaVersion, 1);
  assert.equal(envelope.data.codec, "gzip-base64-v1");
  const bytes = gunzipSync(Buffer.from(envelope.data.payload, "base64"));
  assert.ok(bytes.toString("utf8").startsWith("return {"));
  const request = observed.find((line) => line.startsWith("SLOTBOUND_PAS_STARTUP_REQUEST "));
  const root = request.slice("SLOTBOUND_PAS_STARTUP_REQUEST ".length).replace(/\/slotbound-pas-startup$/, "");
  await frame.evaluate(({ data, dir }) => {
    try { Module.FS_unlink(`${dir}/slotbound-host-checkpoint`); } catch {}
    Module.FS_createDataFile(dir, "slotbound-host-checkpoint", new Uint8Array(data), true, true);
  }, { data: [...bytes], dir: root });
  const verified = waitForObserved(page, observed, `SLOTBOUND_WRITE_HOST_BYTES_OK ${index + 1}`);
  await page.keyboard.press(index === 0 ? "F10" : index === 1 ? "F11" : "F12");
  await verified;
}

async function runWriteCase(browser, url, item) {
  const page = await browser.newPage({ viewport: { width: 1440, height: 940 } });
  try {
    await page.addInitScript((data) => {
      window.caseData = data;
      window.slotboundPasTestHoldUntilSecond = true;
      window.statusHistory = [];
      document.addEventListener("DOMContentLoaded", () => {
        new MutationObserver(() => {
          const text = document.querySelector('[role="status"]')?.textContent;
          if (text) window.statusHistory.push(text);
        }).observe(document.body, { childList: true, subtree: true, characterData: true });
      });
    }, item);
    const observed = [];
    page.on("console", (message) => observed.push(message.text()));
    page.on("pageerror", (error) => observed.push(`pageerror: ${error.message}`));
    await page.goto(url, { waitUntil: "domcontentloaded" });
    await page.waitForFunction(() => window.readCount === 1);
    assert.equal(await page.evaluate(() => window.writeCount), 0);
    await page.evaluate(() => window.releaseRead());
    if (item.failed) {
      await page.frameLocator("iframe").getByRole("button", { name: "Reload and retry" }).waitFor();
      assert.equal(await page.evaluate(() => window.readyCount), 0);
      assert.equal(await page.evaluate(() => window.writeCount), 0);
      return;
    }
    await page.waitForFunction(() => window.readyCount === 1, null, { timeout: 120000 });
    const frame = page.frames().find((entry) => entry.url().includes("/index.html"));
    if (!item.noWrite) {
      await frame.evaluate(() => {
        Module.print("SLOTBOUND_PAS_SAVE_BEGIN 1");
        Module.print("SLOTBOUND_PAS_SAVE_CHUNK !!!!");
        Module.print("SLOTBOUND_PAS_SAVE_END");
      });
      await page.frameLocator("iframe").getByRole("status").filter({ hasText: "error" }).waitFor();
      assert.equal(await page.evaluate(() => window.writeCount), 0);
    }
    await waitForObserved(page, observed, "SLOTBOUND_WEB_GUIDED_PLAY ");
    const captured = waitForObserved(page, observed, "SLOTBOUND_WRITE_CAPTURE 2 ", 180000);
    await frame.locator("#canvas").click({ position: { x: 10, y: 10 } });
    await page.keyboard.press("F8");
    await captured;
    await checkWriteCase(page, frame, observed, item);
  } finally {
    await page.close();
  }
}

async function checkWriteCase(page, frame, observed, item) {
  const captures = observed.filter((line) => line.startsWith("SLOTBOUND_WRITE_CAPTURE "));
  assert.equal(captures.length, 2, observed.slice(-15).join(" | "));
  assert.notEqual(captures[0].replace(/^SLOTBOUND_WRITE_CAPTURE \d /, ""), captures[1].replace(/^SLOTBOUND_WRITE_CAPTURE \d /, ""));
  const status = page.frameLocator("iframe").getByRole("status");
  if (item.noWrite) {
    await status.filter({ hasText: "error" }).waitFor();
    assert.equal(await page.evaluate(() => window.writeCount), 0);
    return;
  }
  await page.waitForFunction(() => window.hostWrites.length === 1 && typeof window.releaseWrite1 === "function");
  assert.equal(await page.evaluate(() => window.hostWrites.length), 1);
  assert.match(await status.textContent(), /pending/);
  assert.ok((await frame.evaluate(() => window.statusHistory)).some((value) => value.includes("pending")));
  if (item.timeout) {
    await status.filter({ hasText: "unknown-outcome" }).waitFor({ timeout: 15000 });
    await page.evaluate(() => window.releaseWrite1());
    await page.waitForFunction(() => window.hostCompleted.includes(1));
    await page.waitForTimeout(500);
    assert.equal(await page.evaluate(() => window.hostWrites.length), 1);
    return;
  }
  await page.evaluate(() => window.releaseWrite1());
  await page.waitForFunction(() => window.hostWrites.length === 2 && typeof window.releaseWrite2 === "function", null, { timeout: 4000 });
  await status.filter({ hasText: item.writeFailure ? "1 error" : "1 queued" }).waitFor({ timeout: 3000 });
  assert.match(await status.textContent(), /2 pending/);
  await page.evaluate(() => window.releaseWrite2());
  await status.filter({ hasText: "2 synced" }).waitFor({ timeout: 4000 });
  if (item.writeFailure) assert.match(await status.textContent(), /1 error/);
  else for (let i = 0; i < 2; i++) await verifyHostCheckpoint(page, frame, observed, i);
  assert.ok(!observed.some((line) => line.startsWith("SLOTBOUND_WEB_ERROR") || line.startsWith("pageerror:")), observed.slice(-15).join(" | "));
}

if (runtimeStartup) test("RuntimeClient PAS checkpoint writes", { timeout: 600000 }, async (t) => {
  const server = createServer((request, response) => serve(request, response, "web-solo-pas-write-smoke"));
  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
  t.after(() => server.close());
  const browser = await chromium.launch();
  t.after(() => browser.close());
  const cases = [
    { write: true, saved: null }, { write: true, saved: null, writeFailure: true },
    { write: true, saved: null, timeout: true }, { write: true, saved: null, noWrite: true },
    { write: true, failed: true },
  ];
  for (const item of cases) {
    t.diagnostic(`write case: ${JSON.stringify(item)}`);
    await runWriteCase(browser, `http://127.0.0.1:${server.address().port}`, item);
  }
});

if (runtimeStartup) test("writable PAS bridge startup and handoff", { timeout: 240000 }, async (t) => {
  const server = createServer((request, response) => serve(request, response, "web-solo-pas-writable"));
  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
  t.after(() => server.close());
  const browser = await chromium.launch();
  t.after(() => browser.close());
  for (const item of [{ write: false }, { write: true }, { write: true, writeFailure: true }, { write: true, timeout: true }, { write: true, conflict: true }, { write: true, syncError: true }]) {
    const page = await browser.newPage();
    try {
      await page.addInitScript((data) => {
        window.caseData = { ...data, saved: null };
        window.slotboundRuntimeTestObserver = true;
      }, item);
      await page.goto(`http://127.0.0.1:${server.address().port}`, { waitUntil: "domcontentloaded" });
      if (!item.write) {
        await page.frameLocator("iframe").getByRole("button", { name: "Reload and retry" }).waitFor();
        assert.equal(await page.evaluate(() => window.readCount), 0);
        assert.equal(await page.evaluate(() => window.readyCount), 0);
        continue;
      }
      await page.waitForFunction(() => window.readCount === 1);
      await page.evaluate(() => window.releaseRead());
      await page.waitForFunction(() => window.readyCount === 1, null, { timeout: 120000 });
      const frame = page.frames().find((entry) => entry.url().includes("/index.html"));
      await frame.locator("#canvas").click({ position: { x: 10, y: 10 } });
      await page.keyboard.press("F5");
      await page.waitForFunction(() => window.hostWrites.length === 1 && typeof window.releaseWrite1 === "function");
      const status = page.frameLocator("iframe").getByRole("status");
      assert.match(await status.textContent(), /pending/);
      const payload = await page.evaluate(() => window.hostWrites[0].data.payload);
      assert.match(gunzipSync(Buffer.from(payload, "base64")).toString(), /originite.*123/);
      if (item.writeFailure || item.syncError) {
        await page.keyboard.press("F5");
        await status.filter({ hasText: "2 pending" }).waitFor();
      }
      if (item.syncError) {
        await page.evaluate(() => window.notifySyncError());
        await status.filter({ hasText: "error" }).waitFor();
      }
      if (item.conflict) {
        await page.evaluate(() => window.notifyConflict());
        await status.filter({ hasText: "conflict" }).waitFor();
        await page.evaluate(() => window.releaseWrite1());
        await page.waitForFunction(() => window.hostCompleted.includes(1));
        await page.keyboard.press("F5");
        assert.equal(await page.evaluate(() => window.writeCount), 1);
        continue;
      }
      if (item.timeout) {
        await status.filter({ hasText: "unknown-outcome" }).waitFor({ timeout: 15000 });
        await page.evaluate(() => window.releaseWrite1());
        await page.waitForFunction(() => window.hostCompleted.includes(1));
        await frame.evaluate(() => {
          Module.print("SLOTBOUND_PAS_SAVE_BEGIN 3");
          Module.print("SLOTBOUND_PAS_SAVE_CHUNK YWJj");
          Module.print("SLOTBOUND_PAS_SAVE_END");
        });
        assert.equal(await page.evaluate(() => window.writeCount), 1);
      } else {
        await page.evaluate(() => window.releaseWrite1());
        await status.filter({ hasText: item.writeFailure ? "error" : "queued" }).waitFor();
        if (item.writeFailure || item.syncError) {
          await status.filter({ hasText: "2 error" }).waitFor();
          assert.equal(await page.evaluate(() => window.writeCount), 1);
        }
      }
    } finally {
      await page.close();
    }
  }
});

if (runtimeStartup) test("writable PAS menu settings survive reload", { timeout: 240000 }, async (t) => {
  const server = createServer((request, response) => serve(request, response, "web-solo-pas-writable"));
  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
  t.after(() => server.close());
  const browser = await chromium.launch();
  t.after(() => browser.close());
  const page = await browser.newPage({ viewport: { width: 1440, height: 940 } });
  t.after(() => page.close());
  await page.addInitScript(() => {
    window.caseData = { write: true, saved: null };
    window.slotboundRuntimeTestObserver = true;
  });
  const observed = [];
  page.on("console", (message) => observed.push(message.text()));
  await page.goto(`http://127.0.0.1:${server.address().port}`, { waitUntil: "domcontentloaded" });
  await page.waitForFunction(() => window.readCount === 1);
  await page.evaluate(() => window.releaseRead());
  await page.waitForFunction(() => window.readyCount === 1, null, { timeout: 120000 });
  await waitForObserved(page, observed, "SLOTBOUND_WEB_MENU_READY ");
  assert.ok(observed.includes("SLOTBOUND_PAS_VSYNC true"));
  const frame = page.frames().find((entry) => entry.url().includes("/index.html"));
  const canvas = frame.locator("#canvas");
  await click(canvas, observed.find((line) => line.startsWith("SLOTBOUND_WEB_MENU_READY ")));
  await waitForObserved(page, observed, "SLOTBOUND_PAS_VSYNC_CONTROL ");
  await waitForObserved(page, observed, "SLOTBOUND_PAS_RESET_DISABLED true");
  await click(canvas, observed.find((line) => line.startsWith("SLOTBOUND_PAS_VSYNC_CONTROL ")));
  await page.keyboard.press("Escape");
  await page.waitForFunction(() => window.hostWrites.length === 1 && typeof window.releaseWrite1 === "function");
  const saved = await page.evaluate(() => window.hostWrites[0]);
  const source = gunzipSync(Buffer.from(saved.data.payload, "base64")).toString();
  assert.match(source, /\["vsyncEnabled"\]\s*=\s*false/);
  await page.evaluate(() => window.releaseWrite1());
  await page.frameLocator("iframe").getByRole("status").filter({ hasText: "1 queued" }).waitFor();
  await page.evaluate((envelope) => {
    window.caseData.retrySaved = { slotId: envelope.slotId, schemaVersion: envelope.schemaVersion, data: envelope.data };
  }, saved);
  await frame.evaluate(() => {
    const link = document.createElement("a");
    link.href = location.href;
    link.rel = "noreferrer";
    document.body.append(link);
    link.click();
  });
  await page.waitForFunction(() => window.readCount === 2, null, { timeout: 30000 });
  const restored = page.waitForEvent("console", {
    predicate: (message) => message.text() === "SLOTBOUND_PAS_VSYNC false",
    timeout: 120000,
  });
  await page.evaluate(() => window.releaseRead());
  await restored;
  assert.equal(await page.evaluate(() => window.writeCount), 1);
});

if (runtimeStartup) test("automatic PAS wave checkpoint", { timeout: 300000 }, async (t) => {
  const directory = process.env.SLOTBOUND_WRITABLE_SMOKE === "1" ? "web-solo-pas-writable-smoke" : "web-solo-pas-write-smoke";
  const server = createServer((request, response) => serve(request, response, directory));
  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
  t.after(() => server.close());
  const browser = await chromium.launch();
  t.after(() => browser.close());
  const page = await browser.newPage({ viewport: { width: 1440, height: 940 } });
  t.after(() => page.close());
  await page.addInitScript(() => { window.caseData = { write: true, saved: null }; });
  const observed = [];
  page.on("console", (message) => observed.push(message.text()));
  page.on("pageerror", (error) => observed.push(`pageerror: ${error.message}`));
  await page.goto(`http://127.0.0.1:${server.address().port}`, { waitUntil: "domcontentloaded" });
  await page.waitForFunction(() => window.readCount === 1);
  await page.evaluate(() => window.releaseRead());
  await page.waitForFunction(() => window.readyCount === 1, null, { timeout: 120000 });
  const frame = page.frames().find((entry) => entry.url().includes("/index.html"));
  await waitForObserved(page, observed, "SLOTBOUND_WEB_GUIDED_PLAY ");
  await frame.locator("#canvas").click({ position: { x: 10, y: 10 } });
  await page.keyboard.press(process.env.SLOTBOUND_ENDLESS_SMOKE === "1" ? "F3" : "F6");
  await page.waitForFunction(() => window.hostWrites.length === 1 && typeof window.releaseWrite1 === "function", null, { timeout: 120000 });
  assert.match(await page.frameLocator("iframe").getByRole("status").textContent(), /1 pending/);
  await page.evaluate(() => window.releaseWrite1());
  await page.frameLocator("iframe").getByRole("status").filter({ hasText: "1 queued" }).waitFor();
  await waitForObserved(page, observed, "SLOTBOUND_AUTO_MIDWAVE_SAVE", 180000);
  await page.waitForFunction(() => window.hostWrites.length === 2 && typeof window.releaseWrite2 === "function", null, { timeout: 180000 });
  const status = page.frameLocator("iframe").getByRole("status");
  assert.match(await status.textContent(), /2 pending/);
  // The host can acknowledge before the next spin animation; timeout is tested separately.
  await page.evaluate(() => window.releaseWrite2());
  try { await waitForObserved(page, observed, "SLOTBOUND_AUTO_ADVANCED", 180000); }
  catch (error) { throw new Error(`${error.message}; ${observed.filter(line => line.startsWith("SLOTBOUND_") || line.startsWith("pageerror:")).slice(-20).join(" | ")}`); }
  assert.ok(observed.includes("SLOTBOUND_AUTO_CAPTURE 1 wave=1"));
  assert.ok(observed.includes("SLOTBOUND_AUTO_CAPTURE 2 wave=2"));
  await status.filter({ hasText: "2 synced" }).waitFor();
  for (let i = 0; i < 2; i++) await verifyHostCheckpoint(page, frame, observed, i);
  await page.waitForTimeout(500);
  assert.equal(await page.evaluate(() => window.writeCount), 2);
  assert.ok(!observed.some((line) => line.startsWith("SLOTBOUND_WEB_ERROR") || line.startsWith("pageerror:")), observed.slice(-15).join(" | "));
});

if (runtimeStartup) test("writable PAS seeded battle terminal outcomes", { timeout: 900000 }, async (t) => {
  const server = createServer((request, response) => serve(request, response, "web-solo-pas-writable-smoke"));
  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
  t.after(() => server.close());
  const browser = await chromium.launch();
  t.after(() => browser.close());
  for (const item of [
    { key: "F1", endless: false, victory: false },
    { key: "F5", endless: true, victory: false },
    { key: "v", endless: false, victory: true },
  ]) {
    const page = await browser.newPage({ viewport: { width: 1440, height: 940 } });
    try {
      await page.addInitScript(() => { window.caseData = { write: true, saved: null }; });
      const observed = [];
      page.on("console", (message) => observed.push(message.text()));
      page.on("pageerror", (error) => observed.push(`pageerror: ${error.message}`));
      await page.goto(`http://127.0.0.1:${server.address().port}`, { waitUntil: "domcontentloaded" });
      await page.waitForFunction(() => window.readCount === 1);
      await page.evaluate(() => window.releaseRead());
      await page.waitForFunction(() => window.readyCount === 1, null, { timeout: 120000 });
      const frame = page.frames().find((entry) => entry.url().includes("/index.html"));
      await waitForObserved(page, observed, "SLOTBOUND_WEB_GUIDED_PLAY ");
      await frame.locator("#canvas").click({ position: { x: 10, y: 10 } });
      await page.keyboard.press(item.key);
      for (let i = 1; i <= 2; i++) {
        await page.waitForFunction((index) => typeof window["releaseWrite" + index] === "function", i, { timeout: 180000 });
        await page.evaluate((index) => window["releaseWrite" + index](), i);
      }
      await page.frameLocator("iframe").getByRole("status").filter({ hasText: "2 synced" }).waitFor();
      await waitForObserved(page, observed, "SLOTBOUND_AUTO_TERMINAL_STABLE", 180000);
      const terminal = observed.find((line) => line.startsWith("SLOTBOUND_AUTO_TERMINAL balance="));
      const match = /^SLOTBOUND_AUTO_TERMINAL balance=(\d+) endless=(true|false) victory=(true|false)$/.exec(terminal);
      assert.ok(match, observed.slice(-20).join(" | "));
      assert.equal(match[2], String(item.endless));
      assert.equal(match[3], String(item.victory));
      assert.ok(observed.includes(item.victory ? "SLOTBOUND_AUTO_FINAL_WAVE_SEEDED" : "SLOTBOUND_AUTO_WEAK_DEFENSE"));
      await verifyHostCheckpoint(page, frame, observed, 1);
      await page.evaluate(() => {
        const saved = window.hostWrites[1];
        window.caseData.retrySaved = { slotId: saved.slotId, schemaVersion: saved.schemaVersion, data: saved.data };
      });
      await frame.evaluate(() => {
        const link = document.createElement("a");
        link.href = location.href;
        link.rel = "noreferrer";
        document.body.append(link);
        link.click();
      });
      await page.waitForFunction(() => window.readCount === 2, null, { timeout: 30000 });
      const expected = `SLOTBOUND_PAS_TERMINAL_LOADED balance=${match[1]} campaign=false endless=false other=true best=${item.endless} recent=${item.endless ? 1 : 0} cleared=${item.victory}`;
      const restored = page.waitForEvent("console", {
        predicate: (message) => message.text() === expected, timeout: 120000,
      });
      await page.evaluate(() => window.releaseRead());
      await restored;
      await waitForObserved(page, observed,
        `SLOTBOUND_PAS_TERMINAL_RELOAD_STABLE balance=${match[1]} recent=${item.endless ? 1 : 0}`, 30000);
      assert.equal(await page.evaluate(() => window.writeCount), 2);
      assert.ok(!observed.some((line) => line.startsWith("SLOTBOUND_WEB_ERROR") || line.startsWith("pageerror:")),
        observed.slice(-20).join(" | "));
    } finally {
      await page.close();
    }
  }
});

if (runtimeStartup) test("writable PAS blocks writes after wave callback failure", { timeout: 600000 }, async (t) => {
  const server = createServer((request, response) => serve(request, response, "web-solo-pas-writable-smoke"));
  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
  t.after(() => server.close());
  const browser = await chromium.launch();
  t.after(() => browser.close());
  for (const key of ["x", "z"]) {
    const page = await browser.newPage({ viewport: { width: 1440, height: 940 } });
    try {
      await page.addInitScript(() => { window.caseData = { write: true, saved: null }; });
      const observed = [];
      page.on("console", (message) => observed.push(message.text()));
      await page.goto(`http://127.0.0.1:${server.address().port}`, { waitUntil: "domcontentloaded" });
      await page.waitForFunction(() => window.readCount === 1);
      await page.evaluate(() => window.releaseRead());
      await page.waitForFunction(() => window.readyCount === 1, null, { timeout: 120000 });
      const frame = page.frames().find((entry) => entry.url().includes("/index.html"));
      await waitForObserved(page, observed, "SLOTBOUND_WEB_GUIDED_PLAY ");
      await frame.locator("#canvas").click({ position: { x: 10, y: 10 } });
      await page.keyboard.press(key);
      await page.waitForFunction(() => typeof window.releaseWrite1 === "function", null, { timeout: 120000 });
      await page.evaluate(() => window.releaseWrite1());
      await page.frameLocator("iframe").getByRole("status").filter({ hasText: "error" }).waitFor({ timeout: 180000 });
      await waitForObserved(page, observed, "SLOTBOUND_AUTO_CALLBACK_FAILURE_STABLE", 180000);
      await frame.evaluate(() => {
        Module.print("SLOTBOUND_PAS_SAVE_BEGIN 3");
        Module.print("SLOTBOUND_PAS_SAVE_CHUNK YWJj");
        Module.print("SLOTBOUND_PAS_SAVE_END");
      });
      assert.equal(await page.evaluate(() => window.writeCount), 1);
    } finally {
      await page.close();
    }
  }
});

if (runtimeStartup) test("writable PAS forfeit checkpoint", { timeout: 300000 }, async (t) => {
  const server = createServer((request, response) => serve(request, response, "web-solo-pas-writable-smoke"));
  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
  t.after(() => server.close());
  const browser = await chromium.launch();
  t.after(() => browser.close());
  const page = await browser.newPage({ viewport: { width: 1440, height: 940 } });
  t.after(() => page.close());
  await page.addInitScript(() => { window.caseData = { write: true, saved: null }; });
  const observed = [];
  page.on("console", (message) => observed.push(message.text()));
  page.on("pageerror", (error) => observed.push(`pageerror: ${error.message}`));
  await page.goto(`http://127.0.0.1:${server.address().port}`, { waitUntil: "domcontentloaded" });
  await page.waitForFunction(() => window.readCount === 1);
  await page.evaluate(() => window.releaseRead());
  await page.waitForFunction(() => window.readyCount === 1, null, { timeout: 120000 });
  const frame = page.frames().find((entry) => entry.url().includes("/index.html"));
  await waitForObserved(page, observed, "SLOTBOUND_WEB_GUIDED_PLAY ");
  await frame.locator("#canvas").click({ position: { x: 10, y: 10 } });
  await page.keyboard.press("F4");
  for (let i = 1; i <= 3; i++) {
    await page.waitForFunction((index) => typeof window["releaseWrite" + index] === "function", i, { timeout: 180000 });
    await page.evaluate((index) => window["releaseWrite" + index](), i);
  }
  await waitForObserved(page, observed, "SLOTBOUND_AUTO_FORFEIT", 180000);
  await page.frameLocator("iframe").getByRole("status").filter({ hasText: "3 synced" }).waitFor();
  await verifyHostCheckpoint(page, frame, observed, 2);
  assert.equal(await page.evaluate(() => window.writeCount), 3);
  assert.ok(!observed.some((line) => line.startsWith("SLOTBOUND_WEB_ERROR") || line.startsWith("pageerror:")));
  await page.evaluate(() => {
    const saved = window.hostWrites[2];
    window.caseData.retrySaved = { slotId: saved.slotId, schemaVersion: saved.schemaVersion, data: saved.data };
  });
  await frame.evaluate(() => {
    const link = document.createElement("a");
    link.href = location.href;
    link.rel = "noreferrer";
    document.body.append(link);
    link.click();
  });
  await page.waitForFunction(() => window.readCount === 2, null, { timeout: 30000 });
  const restored = page.waitForEvent("console", {
    predicate: (message) => message.text() === "SLOTBOUND_PAS_RETURN_LOADED 0",
    timeout: 120000,
  });
  await page.evaluate(() => window.releaseRead());
  await restored;
  assert.equal(await page.evaluate(() => window.writeCount), 3);
});

if (runtimeStartup) test("writable PAS return restores checkpoint", { timeout: 300000 }, async (t) => {
  const server = createServer((request, response) => serve(request, response, "web-solo-pas-writable-smoke"));
  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
  t.after(() => server.close());
  const browser = await chromium.launch();
  t.after(() => browser.close());
  const page = await browser.newPage({ viewport: { width: 1440, height: 940 } });
  t.after(() => page.close());
  await page.addInitScript(() => { window.caseData = { write: true, saved: null }; });
  const observed = [];
  page.on("console", (message) => observed.push(message.text()));
  await page.goto(`http://127.0.0.1:${server.address().port}`, { waitUntil: "domcontentloaded" });
  await page.waitForFunction(() => window.readCount === 1);
  await page.evaluate(() => window.releaseRead());
  await page.waitForFunction(() => window.readyCount === 1, null, { timeout: 120000 });
  const frame = page.frames().find((entry) => entry.url().includes("/index.html"));
  const canvas = frame.locator("#canvas");
  await waitForObserved(page, observed, "SLOTBOUND_WEB_GUIDED_PLAY ");
  await canvas.click({ position: { x: 10, y: 10 } });
  await page.keyboard.press("F2");
  for (let i = 1; i <= 2; i++) {
    await page.waitForFunction((index) => typeof window["releaseWrite" + index] === "function", i, { timeout: 180000 });
    await page.evaluate((index) => window["releaseWrite" + index](), i);
  }
  await page.frameLocator("iframe").getByRole("status").filter({ hasText: "2 synced" }).waitFor();
  await page.evaluate(() => {
    const saved = window.hostWrites[1];
    window.caseData.retrySaved = { slotId: saved.slotId, schemaVersion: saved.schemaVersion, data: saved.data };
  });
  async function observedSignal(prefix) {
    await waitForObserved(page, observed, prefix, 180000);
    return observed.find((line) => line.startsWith(prefix));
  }
  await click(canvas, await observedSignal("SLOTBOUND_WEB_PAUSE_BUTTON "));
  await click(canvas, await observedSignal("SLOTBOUND_WEB_TO_MENU "), true);
  const cancel = await observedSignal("SLOTBOUND_WEB_CANCEL ");
  const nextMenu = page.waitForEvent("console", {
    predicate: (message) => message.text().startsWith("SLOTBOUND_WEB_TO_MENU "),
    timeout: 30000,
  });
  await click(canvas, cancel);
  await click(canvas, (await nextMenu).text(), true);
  await click(canvas, await observedSignal("SLOTBOUND_WEB_CONFIRM "));
  await page.waitForFunction(() => window.readCount === 2, null, { timeout: 30000 });
  await page.evaluate(() => window.releaseRead());
  try { await waitForObserved(page, observed, "SLOTBOUND_PAS_RETURN_LOADED 2"); }
  catch (error) {
    throw new Error(`${error.message}; ${observed.filter(line => line.startsWith("SLOTBOUND_")).slice(-20).join(" | ")}`);
  }
  assert.equal(await page.evaluate(() => window.writeCount), 2);
});

if (startupSmoke) test("browser native startup restore", { timeout: 300000 }, async (t) => {
  const server = createServer((request, response) => serve(request, response));
  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
  t.after(() => server.close());
  const browser = await chromium.launch();
  t.after(() => browser.close());
  // This is the native serializer's Lua table syntax, not JSON.
  const native = 'return {["unlockedStages"]={[2]=true,},["runSaves"]={[2]={["version"]=1,["stage"]=2,["difficulty"]=1,["wave"]=3,["state"]={},},},}';
  const cases = [
    { name: "empty", input: { status: "empty" }, loaded: "unlock=false slot=false wave=0" },
    { name: "present", input: { status: "present", bytes: [...Buffer.from(native)] }, loaded: "unlock=true slot=true wave=3" },
    { name: "invalid", input: { status: "present", bytes: [...Buffer.from("not a save")] }, error: "Browser startup save is invalid." },
    { name: "missing", error: "Browser startup save handoff is missing or invalid." },
    { name: "malformed", input: { status: "unknown" }, error: "Browser startup save handoff is missing or invalid." },
    { name: "unreadable", input: { status: "empty", dataDirectory: true }, error: "Browser startup save handoff is missing or invalid." },
    { name: "failed-read", input: { status: "empty", bytes: [1], failRead: true }, error: "Browser startup save handoff is missing or invalid." },
    { name: "failed-handoff", input: { status: "empty", failHandoff: true }, error: "Browser startup save handoff is missing or invalid." },
  ];
  for (const item of cases) {
    const page = await browser.newPage({ viewport: { width: 1440, height: 940 } });
    await page.addInitScript((input) => { window.slotboundStartupSmoke = input; }, item.input);
    const observations = [];
    const signals = [];
    page.on("console", (message) => {
      const text = message.text();
      observations.push(text);
      const signal = /^(SLOTBOUND_(?:PAS_STARTUP|WEB)_[A-Z_]+)/.exec(text);
      if (signal) signals.push(signal[1]);
    });
    const phase = async (label, action, timeout = 30000) => {
      let timer;
      try {
        return await Promise.race([
          action(),
          new Promise((_, reject) => {
            timer = setTimeout(() => reject(new Error(`${item.name}: ${label} timed out; signals=${signals.join(",")}`)), timeout);
          }),
        ]);
      } finally {
        clearTimeout(timer);
      }
    };
    t.diagnostic(`${item.name}: starting`);
    const result = page.waitForEvent("console", {
      predicate: (message) => message.text().startsWith("SLOTBOUND_WEB_ERROR ")
        || message.text().startsWith("SLOTBOUND_WEB_MENU_READY "),
      timeout: 90000,
    });
    result.catch(() => {});
    await phase("navigation", () => page.goto(`http://127.0.0.1:${server.address().port}`), 45000);
    const message = (await phase("startup signal", () => result, 95000)).text();
    const frame = page.frames().find((candidate) => candidate.url().includes("/index.html"));
    assert.ok(frame, item.name);
    if (item.error) {
      assert.ok(message.includes(item.error), `${item.name}: ${message}`);
      await page.waitForTimeout(500);
      assert.ok(!observations.some((line) => line.startsWith("SLOTBOUND_WEB_MENU_READY ")), item.name);
      assert.ok(!signals.includes("SLOTBOUND_PAS_STARTUP_ACCEPTED"), item.name);
    } else {
      assert.ok(message.startsWith("SLOTBOUND_WEB_MENU_READY "), `${item.name}: ${message}`);
      assert.equal(await phase("isolation check", () => frame.evaluate(() => crossOriginIsolated)), false);
      assert.ok(observations.includes(`SLOTBOUND_PAS_STARTUP_ACCEPTED ${item.name}`), item.name);
      assert.ok(observations.includes(`SLOTBOUND_PAS_STARTUP_LOADED ${item.loaded}`), item.name);
      assert.equal(await phase("acceptance check", () => frame.evaluate(() => window.slotboundStartupAccepted)), true);
      const settings = page.waitForEvent("console", {
        predicate: (entry) => entry.text().startsWith("SLOTBOUND_WEB_SETTINGS_OPEN"), timeout: 30000,
      });
      settings.catch(() => {});
      await phase("settings click", () => click(page.frameLocator("iframe").locator("#canvas"), message), 35000);
      await phase("settings signal", () => settings, 35000);
    }
    await phase("cleanup", () => page.close(), 15000);
    t.diagnostic(`${item.name}: completed; signals=${signals.join(",")}`);
  }
});

function canonicalJson(value) {
  if (value === null || typeof value !== "object") return JSON.stringify(value);
  if (Array.isArray(value)) return `[${value.map(canonicalJson).join(",")}]`;
  return `{${Object.keys(value).sort().map((key) => `${JSON.stringify(key)}:${canonicalJson(value[key])}`).join(",")}}`;
}

if (soloSmoke) test("wave-start checkpoint", { timeout: 240000 }, async (t) => {
  const server = createServer((request, response) => serve(request, response));
  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
  t.after(() => server.close());
  const browser = await chromium.launch();
  t.after(() => browser.close());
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
  await page.goto(`http://127.0.0.1:${server.address().port}`);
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

if (soloSmoke) test("native checkpoint round trip", { timeout: 240000 }, async (t) => {
  const server = createServer((request, response) => serve(request, response));
  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
  t.after(() => server.close());
  const browser = await chromium.launch();
  t.after(() => browser.close());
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
  await page.goto(`http://127.0.0.1:${server.address().port}`);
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

if (soloSmoke) test("late checkpoint envelope sizes", { timeout: 240000 }, async (t) => {
  const server = createServer((request, response) => serve(request, response));
  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
  t.after(() => server.close());
  const browser = await chromium.launch();
  t.after(() => browser.close());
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
  await page.goto(`http://127.0.0.1:${server.address().port}`);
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

if (soloSmoke) test("browser checkpoint codec", { timeout: 120000 }, async (t) => {
  const server = createServer((request, response) => serve(request, response));
  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
  t.after(() => server.close());
  const browser = await chromium.launch();
  t.after(() => browser.close());
  const page = await browser.newPage();
  await page.goto(`http://127.0.0.1:${server.address().port}/index.html`);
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

if (soloSmoke) test("split stage assets preserve bytes and startup archive layout", () => {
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

if (soloSmoke) test("stage bridge deduplicates, discards stale completions and retries failures", async () => {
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

if (soloSmoke) test("normal solo root reaches menu without requesting stage music", { timeout: 90000 }, async (t) => {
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

test(scenario, { timeout: soloSmoke ? 900000 : 65000 }, async (t) => {
  let failStage = soloSmoke;
  const stageRequests = [];
  const server = createServer((request, response) => {
    if (request.url.startsWith("/stage-music/")) {
      stageRequests.push(request.url);
      if (failStage) {
        failStage = false;
        response.writeHead(503).end();
        return;
      }
    }
    serve(request, response);
  });
  await new Promise((resolve, reject) => {
    server.once("error", reject);
    server.listen(0, "127.0.0.1", resolve);
  });
  t.after(() => server.close());
  const browser = await chromium.launch();
  t.after(() => browser.close());
  const page = await browser.newPage({ viewport: { width: 1440, height: 940 } });
  const errors = [];
  const observations = [];
  page.on("pageerror", (error) => errors.push(error.message));
  page.on("response", (response) => {
    if (!response.ok() && !(soloSmoke && response.status() === 503 && response.url().includes("/stage-music/"))) errors.push(`${response.status()} ${response.url()}`);
  });
  page.on("console", (message) => {
    if (process.env.SLOTBOUND_WEB_DEBUG) t.diagnostic(message.text());
    if (message.text().startsWith("SLOTBOUND_WEB_")) {
      observations.push(message.text());
      if (observations.length > 12) observations.shift();
    }
    if ((message.type() === "error" && !(soloSmoke && message.text().includes("503")))
        || message.text().startsWith("SLOTBOUND_WEB_ERROR")) {
      errors.push(message.text());
    }
  });
  const signal = (prefix, timeout = 10000) => {
    const pending = page.waitForEvent("console", {
      predicate: (message) => message.text().startsWith(prefix) || message.text().startsWith("SLOTBOUND_WEB_ERROR"),
      timeout,
    }).catch((error) => {
      throw new Error(`waiting for ${prefix}: ${error.message}; recent observations: ${observations.join(" | ")}`);
    }).then((message) => {
      assert.ok(message.text().startsWith(prefix), message.text());
      return message.text();
    });
    pending.catch(() => {}); // Parallel signals may reject before their turn to be awaited.
    return pending;
  };
  const canvas = page.frameLocator("iframe").locator("#canvas");
  if (soloSmoke) {
    const failed = signal("SLOTBOUND_STAGE_MUSIC_FAILED 1 ", 90000);
    const prompt = await guidedEntry(page, canvas, signal, `http://127.0.0.1:${server.address().port}`,
      () => assert.deepEqual(stageRequests, []));
    await failed;
    assert.equal(stageRequests.length, 1);
    const ready = await guidedEarly(page, canvas, signal, prompt);
    await guidedBattle(page, canvas, signal, ready);
    t.diagnostic("Guided Stage 1 victory, reward spins and Nudge reached Absorb drag with the same roster");
    const pause = await traitAndWaveFixture(page, canvas, signal);
    const campaign = signal("SLOTBOUND_WEB_RETRY_CAMPAIGN ", 600000);
    const stage = signal("SLOTBOUND_WEB_RETRY_STAGE ", 600000);
    const difficulty = signal("SLOTBOUND_WEB_RETRY_DIFFICULTY ", 600000);
    await pauseAndReturn(page, canvas, signal, pause);
    await click(canvas, await campaign);
    await click(canvas, await stage);
    const installed = signal("SLOTBOUND_STAGE_MUSIC_INSTALLED 1", 90000);
    const source = signal("SLOTBOUND_STAGE_MUSIC_SOURCE 1", 90000);
    await retrySelection(page, canvas, await difficulty);
    await installed;
    await source;
    assert.equal(stageRequests.length, 2);
    assert.equal(stageRequests[0], stageRequests[1]);
    assert.match(stageRequests[0], /^\/stage-music\/stage1-[a-f0-9]{64}\.mp3$/);
    t.diagnostic("Guided absorb and trait fixture, battle pause and return-to-menu checks completed");
    assert.deepEqual(errors, []);
    return;
  }
  const [ready] = await Promise.all([
    signal("SLOTBOUND_WEB_MENU_READY ", 45000),
    page.goto(`http://127.0.0.1:${server.address().port}`),
  ]);
  assert.equal(await canvas.evaluate(() => globalThis.crossOriginIsolated), false);
  const position = await canvasPosition(canvas, ready);
  await Promise.all([signal("SLOTBOUND_WEB_SETTINGS_OPEN"), canvas.click({ position })]);
  await Promise.all([signal("SLOTBOUND_WEB_SETTINGS_CLOSED"), page.keyboard.press("Escape")]);
  assert.deepEqual(errors, []);
});

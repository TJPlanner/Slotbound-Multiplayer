const assert = require("node:assert/strict");
const { test } = require("node:test");
const { startBrowserFixture } = require("./web_test_server.cjs");
const { gzipSync } = require("node:zlib");

test("RuntimeClient PAS startup", { timeout: 420000 }, async (t) => {
  const { browser, url } = await startBrowserFixture(t);
  for (const item of startupCases()) {
    await runStartupCase(browser, url, t, item);
  }
});

function startupCases() {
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
  return cases.filter(entry => !process.env.SLOTBOUND_RUNTIME_CASE || entry.name === process.env.SLOTBOUND_RUNTIME_CASE);
}

async function runStartupCase(browser, url, t, item) {
  const page = await browser.newPage({ viewport: { width: 1440, height: 940 } });
  try {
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
    await page.goto(url, { waitUntil: "domcontentloaded" });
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
    if (item.loaded) await checkLoaded(page, item, observations);
    else await checkRejected(page, t, item, observations);
    assert.equal(await page.evaluate(() => window.writeCount), 0, item.name);
    t.diagnostic(`${item.name}: completed`);
  } finally {
    await page.close();
  }
}

async function checkLoaded(page, item, observations) {
  await page.waitForFunction(() => window.readyCount === 1, null, { timeout: 120000 });
  await page.waitForFunction(() => window.readyCount === 1);
  assert.ok(observations.includes(`SLOTBOUND_PAS_STARTUP_ACCEPTED ${item.name}`), item.name);
  assert.ok(observations.includes(`SLOTBOUND_PAS_STARTUP_LOADED ${item.loaded}`), item.name);
  assert.ok(observations.some(line => line.startsWith("SLOTBOUND_WEB_MENU_READY ")), item.name);
  await page.waitForTimeout(300);
  assert.equal(await page.evaluate(() => window.readyCount), 1, item.name);
}

async function checkRejected(page, t, item, observations) {
  const frame = page.frameLocator("iframe");
  const retry = frame.getByRole("button", { name: "Reload and retry" });
  await retry.waitFor({ timeout: 30000 });
  await page.waitForTimeout(300);
  assert.equal(await page.evaluate(() => window.readyCount), 0, item.name);
  assert.ok(!observations.some(line => line.startsWith("SLOTBOUND_WEB_MENU_READY ")), item.name);
  if (item.retrySaved) await checkRetry(page, t, retry, observations);
}

async function checkRetry(page, t, retry, observations) {
  assert.ok(observations.includes("SLOTBOUND_PAS_STARTUP_REJECTED"));
  assert.ok(observations.includes("SLOTBOUND_PAS_STARTUP_REASON native-parser"));
  assert.ok(!observations.some(line => line.startsWith("SLOTBOUND_WEB_ERROR")));
  await retry.click();
  await page.waitForFunction(() => window.readCount === 2, null, { timeout: 30000 });
  assert.equal(await page.evaluate(() => window.readyCount), 0);
  assert.equal(await page.evaluate(() => window.writeCount), 0);
  await seedRetryObserver(page);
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

async function seedRetryObserver(page) {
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
}

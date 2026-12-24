const assert = require("node:assert/strict");
const { test } = require("node:test");
const { click } = require("./web_test_controls.cjs");
const { startBrowserFixture } = require("./web_test_server.cjs");
const { gunzipSync } = require("node:zlib");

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

test("RuntimeClient PAS checkpoint writes", { timeout: 600000 }, async (t) => {
  const { browser, url } = await startBrowserFixture(t, "web-solo-pas-write-smoke");
  const cases = [
    { write: true, saved: null }, { write: true, saved: null, writeFailure: true },
    { write: true, saved: null, timeout: true }, { write: true, saved: null, noWrite: true },
    { write: true, failed: true },
  ];
  for (const item of cases) {
    t.diagnostic(`write case: ${JSON.stringify(item)}`);
    await runWriteCase(browser, url, item);
  }
});

test("writable PAS bridge startup and handoff", { timeout: 240000 }, async (t) => {
  const { browser, url } = await startBrowserFixture(t, "web-solo-pas-writable");
  for (const item of [{ write: false }, { write: true }, { write: true, writeFailure: true }, { write: true, timeout: true }, { write: true, conflict: true }, { write: true, syncError: true }]) {
    const page = await browser.newPage();
    try {
      await page.addInitScript((data) => {
        window.caseData = { ...data, saved: null };
        window.slotboundRuntimeTestObserver = true;
      }, item);
      await page.goto(url, { waitUntil: "domcontentloaded" });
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
      await verifyHandoffOutcome(page, frame, status, item);
    } finally {
      await page.close();
    }
  }
});

async function verifyHandoffOutcome(page, frame, status, item) {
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
    return;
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
}

test("writable PAS menu settings survive reload", { timeout: 240000 }, async (t) => {
  const { browser, url } = await startBrowserFixture(t, "web-solo-pas-writable");
  const page = await browser.newPage({ viewport: { width: 1440, height: 940 } });
  t.after(() => page.close());
  await page.addInitScript(() => {
    window.caseData = { write: true, saved: null };
    window.slotboundRuntimeTestObserver = true;
  });
  const observed = [];
  page.on("console", (message) => observed.push(message.text()));
  await page.goto(url, { waitUntil: "domcontentloaded" });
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

test("automatic PAS wave checkpoint", { timeout: 300000 }, async (t) => {
  const directory = process.env.SLOTBOUND_WRITABLE_SMOKE === "1" ? "web-solo-pas-writable-smoke" : "web-solo-pas-write-smoke";
  const { browser, url } = await startBrowserFixture(t, directory);
  const page = await browser.newPage({ viewport: { width: 1440, height: 940 } });
  t.after(() => page.close());
  await page.addInitScript(() => { window.caseData = { write: true, saved: null }; });
  const observed = [];
  page.on("console", (message) => observed.push(message.text()));
  page.on("pageerror", (error) => observed.push(`pageerror: ${error.message}`));
  await page.goto(url, { waitUntil: "domcontentloaded" });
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

test("writable PAS seeded battle terminal outcomes", { timeout: 900000 }, async (t) => {
  const { browser, url } = await startBrowserFixture(t, "web-solo-pas-writable-smoke");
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
      await page.goto(url, { waitUntil: "domcontentloaded" });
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
      await verifyTerminalReload(page, frame, item, match[1], observed);
    } finally {
      await page.close();
    }
  }
});

async function verifyTerminalReload(page, frame, item, balance, observed) {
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
  const expected = `SLOTBOUND_PAS_TERMINAL_LOADED balance=${balance} campaign=false endless=false other=true best=${item.endless} recent=${item.endless ? 1 : 0} cleared=${item.victory}`;
  const restored = page.waitForEvent("console", {
    predicate: (message) => message.text() === expected, timeout: 120000,
  });
  await page.evaluate(() => window.releaseRead());
  await restored;
  await waitForObserved(page, observed,
    `SLOTBOUND_PAS_TERMINAL_RELOAD_STABLE balance=${balance} recent=${item.endless ? 1 : 0}`, 30000);
  assert.equal(await page.evaluate(() => window.writeCount), 2);
  assert.ok(!observed.some((line) => line.startsWith("SLOTBOUND_WEB_ERROR") || line.startsWith("pageerror:")),
    observed.slice(-20).join(" | "));
}

test("writable PAS blocks writes after wave callback failure", { timeout: 600000 }, async (t) => {
  const { browser, url } = await startBrowserFixture(t, "web-solo-pas-writable-smoke");
  for (const key of ["x", "z"]) {
    const page = await browser.newPage({ viewport: { width: 1440, height: 940 } });
    try {
      await page.addInitScript(() => { window.caseData = { write: true, saved: null }; });
      const observed = [];
      page.on("console", (message) => observed.push(message.text()));
      await page.goto(url, { waitUntil: "domcontentloaded" });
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

test("writable PAS forfeit checkpoint", { timeout: 300000 }, async (t) => {
  const { browser, url } = await startBrowserFixture(t, "web-solo-pas-writable-smoke");
  const page = await browser.newPage({ viewport: { width: 1440, height: 940 } });
  t.after(() => page.close());
  await page.addInitScript(() => { window.caseData = { write: true, saved: null }; });
  const observed = [];
  page.on("console", (message) => observed.push(message.text()));
  page.on("pageerror", (error) => observed.push(`pageerror: ${error.message}`));
  await page.goto(url, { waitUntil: "domcontentloaded" });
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

test("writable PAS return restores checkpoint", { timeout: 300000 }, async (t) => {
  const { browser, url } = await startBrowserFixture(t, "web-solo-pas-writable-smoke");
  const page = await browser.newPage({ viewport: { width: 1440, height: 940 } });
  t.after(() => page.close());
  await page.addInitScript(() => { window.caseData = { write: true, saved: null }; });
  const observed = [];
  page.on("console", (message) => observed.push(message.text()));
  await page.goto(url, { waitUntil: "domcontentloaded" });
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

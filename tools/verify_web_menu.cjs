const assert = require("node:assert/strict");
const { createReadStream } = require("node:fs");
const { createServer } = require("node:http");
const { join } = require("node:path");
const { test } = require("node:test");
const { chromium } = require("playwright");

const soloSmoke = process.env.SLOTBOUND_WEB_SOLO_SMOKE === "1";
const output = soloSmoke ? "web-solo-smoke" : "web-menu";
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

function serve(request, response) {
  if (request.url === "/") {
    const port = request.socket.localPort;
    response.writeHead(200, { "Content-Type": "text/html" });
    response.end(`<link rel="icon" href="data:,"><iframe title="Slotbound" width="1360" height="900" sandbox="allow-scripts allow-same-origin" src="http://localhost:${port}/index.html"></iframe>`);
    return;
  }
  const type = assets[request.url];
  if (!type) {
    response.writeHead(404).end();
    return;
  }
  const file = createReadStream(join(__dirname, "../dist", output, request.url));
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

async function guidedEntry(page, canvas, signal, url) {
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
test(scenario, { timeout: soloSmoke ? 900000 : 65000 }, async (t) => {
  const server = createServer(serve);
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
    if (!response.ok()) errors.push(`${response.status()} ${response.url()}`);
  });
  page.on("console", (message) => {
    if (process.env.SLOTBOUND_WEB_DEBUG) t.diagnostic(message.text());
    if (message.text().startsWith("SLOTBOUND_WEB_")) {
      observations.push(message.text());
      if (observations.length > 12) observations.shift();
    }
    if (message.type() === "error" || message.text().startsWith("SLOTBOUND_WEB_ERROR")) {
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
    const prompt = await guidedEntry(page, canvas, signal, `http://127.0.0.1:${server.address().port}`);
    const ready = await guidedEarly(page, canvas, signal, prompt);
    await guidedBattle(page, canvas, signal, ready);
    t.diagnostic("Guided Stage 1 victory, reward spins and Nudge reached Absorb drag with the same roster");
    const pause = await traitAndWaveFixture(page, canvas, signal);
    await pauseAndReturn(page, canvas, signal, pause);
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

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

const scenario = soloSmoke
  ? "Slotbound completes trait inspection and settles a local wave in a cross-origin iframe"
  : "Slotbound opens and closes its actual settings menu in a cross-origin iframe";
test(scenario, { timeout: soloSmoke ? 240000 : 65000 }, async (t) => {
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
  page.on("pageerror", (error) => errors.push(error.message));
  page.on("response", (response) => {
    if (!response.ok()) errors.push(`${response.status()} ${response.url()}`);
  });
  page.on("console", (message) => {
    if (process.env.SLOTBOUND_WEB_DEBUG) t.diagnostic(message.text());
    if (message.type() === "error" || message.text().startsWith("SLOTBOUND_WEB_ERROR")) {
      errors.push(message.text());
    }
  });
  const signal = (prefix, timeout = 10000) => page.waitForEvent("console", {
    predicate: (message) => message.text().startsWith(prefix) || message.text().startsWith("SLOTBOUND_WEB_ERROR"),
    timeout,
  }).then((message) => {
    assert.ok(message.text().startsWith(prefix), message.text());
    return message.text();
  });
  const canvas = page.frameLocator("iframe").locator("#canvas");
  async function canvasPosition(message) {
    const [, x, y] = message.split(" ").map(Number);
    return canvas.evaluate((element, [x, y]) => ({
      x: x * element.clientWidth / element.width,
      y: y * element.clientHeight / element.height,
    }), [x, y]);
  }
  if (soloSmoke) {
    const [archer] = await Promise.all([
      signal("SLOTBOUND_WEB_TRAIT_ARCHER ", 90000),
      page.goto(`http://127.0.0.1:${server.address().port}`),
    ]);
    const position = await canvasPosition(archer);
    const [icon] = await Promise.all([
      signal("SLOTBOUND_WEB_TRAIT_ICON ", 30000),
      signal("SLOTBOUND_WEB_TRAIT_ARCHER_PINNED"),
      canvas.click({ position }),
    ]);
    const completed = signal("SLOTBOUND_WEB_TRAIT_COMPLETE", 30000);
    const [result] = await Promise.all([
      signal("SLOTBOUND_WEB_SOLO_SETTLED ", 110000),
      completed,
      canvasPosition(icon).then((position) => canvas.hover({ position })),
    ]);
    assert.match(result, /^SLOTBOUND_WEB_SOLO_SETTLED (victory|defeat)$/);
    assert.deepEqual(errors, []);
    return;
  }
  const [ready] = await Promise.all([
    signal("SLOTBOUND_WEB_MENU_READY ", 45000),
    page.goto(`http://127.0.0.1:${server.address().port}`),
  ]);
  assert.equal(await canvas.evaluate(() => globalThis.crossOriginIsolated), false);
  const position = await canvasPosition(ready);
  await Promise.all([signal("SLOTBOUND_WEB_SETTINGS_OPEN"), canvas.click({ position })]);
  await Promise.all([signal("SLOTBOUND_WEB_SETTINGS_CLOSED"), page.keyboard.press("Escape")]);
  assert.deepEqual(errors, []);
});

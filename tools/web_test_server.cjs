const { createServer } = require("node:http");
const { createReadStream, readFileSync } = require("node:fs");
const { join } = require("node:path");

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

const gameId = "test-slotbound";
const PAS_FILES = /^\/web_pas_(?:runtime_startup|storage|codec)\.mjs$/;
const SDK_FILES = /^\/sdk\/(?:[a-zA-Z0-9]+\/)*[a-zA-Z0-9]+\.js$/;

function pasShell(port) {
  return `<link rel="icon" href="data:,"><iframe title="Slotbound" width="1360" height="900"
    sandbox="allow-scripts allow-same-origin" referrerpolicy="no-referrer"></iframe>
    <script type="module">
    ${recordPasWrite.toString()}
    ${readPasProgress.toString()}
    ${savePasProgress.toString()}
    ${mountPasDocument.toString()}
    mountPasDocument(${JSON.stringify(`http://localhost:${port}`)}, ${JSON.stringify(gameId)});
    </script>`;
}

async function mountPasDocument(runtimeOrigin, gameId) {
  const { addFrameListener, mountRuntimeDocument, RuntimeHostBridge } = await import("/sdk/host.js");
  const frame = document.querySelector("iframe");
  window.readyCount = 0;
  window.readCount = 0;
  window.writeCount = 0;
  window.mode = "";
  window.hostWrites = [];
  window.hostCompleted = [];
  const { denied, write, noWrite } = window.caseData;
  const capabilities = denied ? [] : ["storage.getProgress"];
  if (!denied && write && !noWrite) capabilities.push("storage.saveProgress");
  const bridge = new RuntimeHostBridge({
    frame, gameId, runtimeOrigin, initialState: { sound: { muted: false } }, capabilities,
    onReadinessModeChange: mode => { window.mode = mode; },
    onGameReady: () => { window.readyCount++; },
    onStorageRequest: (method, payload) => method === "storage.saveProgress"
      ? savePasProgress(payload) : readPasProgress(method),
  });
  addFrameListener(frame, event => {
    if (event.source === frame.contentWindow && event.origin === runtimeOrigin) recordPasWrite(event.data);
  });
  window.notifyConflict = () => bridge.notifyProgressSync({ slotId: "auto", status: "conflict" });
  window.notifySyncError = () => bridge.notifyProgressSync({ slotId: "auto", status: "error" });
  let dispose;
  let launch = 0;
  function remount() {
    dispose?.();
    // A distinct query forces a fresh document even when the path is unchanged.
    dispose = mountRuntimeDocument(frame, `${runtimeOrigin}/index.html?launch=${++launch}`, gameId, remount);
  }
  bridge.start();
  remount();
}

function recordPasWrite(message) {
  if (message?.type === "RANDSEED_RUNTIME_REQUEST"
      && ["storage.saveProgress", "storage.flush"].includes(message.method)) window.writeCount++;
}

async function readPasProgress(method) {
  if (method !== "storage.getProgress") throw new Error("unexpected storage request");
  window.readCount++;
  const attempt = window.readCount === 1 ? "initial" : "retry";
  console.log("SLOTBOUND_PAS_HOST_READ " + window.readCount);
  await new Promise(resolve => { window.releaseRead = resolve; });
  if (window.caseData.failed) throw new Error("read failed");
  console.log("SLOTBOUND_PAS_HOST_RESPONSE " + window.readCount + " " + attempt);
  return attempt === "initial" ? window.caseData.saved : window.caseData.retrySaved;
}

async function savePasProgress(payload) {
  window.hostWrites.push(payload);
  const index = window.hostWrites.length;
  await new Promise(resolve => { window["releaseWrite" + index] = resolve; });
  window.hostCompleted.push(index);
  if (window.caseData.writeFailure && index === 1) throw new Error("write failed");
  return { status: index === 1 ? "queued" : "synced" };
}

function pasGameHtml(directory, port) {
  const html = readFileSync(join(__dirname, "../dist", directory, "index.html"), "utf8");
  const bootstrap = readFileSync(process.env.RANDSEED_RUNTIME_CHANNEL, "utf8");
  const meta = `<meta name="randseed-game-id" content="${gameId}"><meta name="randseed-host-origin" content="http://127.0.0.1:${port}">`;
  return html.replace("<head>", () => `<head>${meta}<script>${bootstrap}</script>`);
}

function assetType(path) {
  return assets[path] || ((soloSmoke || startupSmoke || runtimeStartup) && /^\/stage-music\/stage[1-6]-[a-f0-9]{64}\.mp3$/.test(path) ? "audio/mpeg" : null)
    || ((soloSmoke || startupSmoke || runtimeStartup) && path === "/web_stage_music.js" ? "text/javascript" : null)
    || (runtimeStartup && (SDK_FILES.test(path) || PAS_FILES.test(path)) ? "text/javascript" : null)
    || (startupSmoke && path === "/web_pas_startup_smoke.js" ? "text/javascript" : null);
}

function serve(request, response, directory = output) {
  const path = request.url.split("?", 1)[0];
  const port = request.socket.localPort;
  if (!runtimeStartup && path === "/web_pas_codec.mjs") {
    response.writeHead(200, { "Content-Type": "text/javascript" });
    createReadStream(join(__dirname, "web_pas_codec.mjs")).pipe(response);
    return;
  }
  if (path === "/") {
    const html = runtimeStartup ? pasShell(port) : `<link rel="icon" href="data:,"><iframe title="Slotbound" width="1360" height="900" sandbox="allow-scripts allow-same-origin" src="http://localhost:${port}/index.html"></iframe>`;
    response.writeHead(200, { "Content-Type": "text/html" }).end(html);
    return;
  }
  if (runtimeStartup && path === "/index.html") {
    response.writeHead(200, { "Content-Type": "text/html" }).end(pasGameHtml(directory, port));
    return;
  }
  const type = assetType(path);
  if (!type) {
    response.writeHead(404).end();
    return;
  }
  const file = createReadStream(join(__dirname, "../dist", directory, path));
  file.once("error", error => response.writeHead(error.code === "ENOENT" ? 404 : 500).end());
  file.once("open", () => file.pipe(response.writeHead(200, { "Content-Type": type })));
}

function requirePasBootstrap() {
  if (!process.env.RANDSEED_RUNTIME_CHANNEL) {
    throw new Error("Set RANDSEED_RUNTIME_CHANNEL to the compatible Gamecreator worker/src/runtime-channel.js for PAS browser tests.");
  }
  readFileSync(process.env.RANDSEED_RUNTIME_CHANNEL);
}

async function startBrowserFixture(t, directory) {
  const server = createServer((request, response) => serve(request, response, directory));
  await new Promise((resolve, reject) => {
    server.once("error", reject);
    server.listen(0, "127.0.0.1", resolve);
  });
  t.after(() => server.close());
  const { chromium } = require("playwright");
  const browser = await chromium.launch();
  t.after(() => browser.close());
  return { browser, url: `http://127.0.0.1:${server.address().port}` };
}

module.exports = { serve, soloSmoke, startupSmoke, runtimeStartup, output, requirePasBootstrap, startBrowserFixture };

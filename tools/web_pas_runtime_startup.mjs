// This opt-in artifact only reads progress. All failures require a reload.
const status = document.createElement("div");
status.setAttribute("role", "alert");
document.body.prepend(status);

function showFailure() {
  status.replaceChildren(document.createTextNode("Unable to load saved progress. "));
  const retry = document.createElement("button");
  retry.textContent = "Reload and retry";
  retry.onclick = () => {
    // A same-frame reload otherwise makes the game itself the referrer. Let
    // the SDK resolve the host from its normal metadata/hostname fallback.
    const link = document.createElement("a");
    link.href = location.href;
    link.rel = "noreferrer";
    document.body.append(link);
    link.click();
    link.remove();
  };
  status.append(retry);
}

function loadScript(src) {
  return new Promise((resolve, reject) => {
    const script = document.createElement("script");
    script.src = src;
    script.onload = resolve;
    script.onerror = reject;
    document.body.append(script);
  });
}

function startNative(bytes) {
  return new Promise((resolve, reject) => {
    let accepted = false;
    let ready = false;
    const timer = setTimeout(() => reject(new Error("Native startup timed out")), 120000);
    const fail = () => {
      clearTimeout(timer);
      showFailure();
      reject(new Error("Native startup failed"));
    };
    const finish = () => {
      if (accepted && ready) { clearTimeout(timer); resolve(); }
    };
    const previous = Module.print || console.log.bind(console);
    Module.print = (message) => {
      if (message === "SLOTBOUND_PAS_STARTUP_REJECTED" || message.startsWith("SLOTBOUND_WEB_ERROR")) {
        if (message === "SLOTBOUND_PAS_STARTUP_REJECTED") previous(message);
        fail();
        return;
      }
      previous(message);
      const request = /^SLOTBOUND_PAS_STARTUP_REQUEST (.+)$/.exec(message);
      if (request) {
        try {
          if (bytes !== null) Module.FS_createDataFile(request[1], "data", bytes, true, true);
          if (window.slotboundRuntimeTestObserver === true)
            Module.FS_createDataFile(request[1].replace(/\/slotbound-pas-startup$/, ""),
              "slotbound-test-observer", new Uint8Array(), true, true);
          Module.FS_createDataFile(request[1], "status",
            new TextEncoder().encode(bytes === null ? "empty" : "present"), true, true);
        } catch { fail(); }
      }
      const acceptance = /^SLOTBOUND_PAS_STARTUP_ACCEPTED (empty|present)$/.exec(message);
      if (acceptance) {
        if (acceptance[1] !== (bytes === null ? "empty" : "present")) { fail(); return; }
        accepted = true;
      }
      if (message.startsWith("SLOTBOUND_WEB_MENU_READY ")) ready = true;
      finish();
    };
    loadScript("game.js").then(() => loadScript("love.js"))
      .then(() => applicationLoad()).catch(fail);
  });
}

async function startup() {
  try {
    const [{ RuntimeClient }, { createCheckpointStorage }] = await Promise.all([
      import("./sdk/index.js"), import("./web_pas_storage.mjs"),
    ]);
    const client = new RuntimeClient({ readinessMode: "game" });
    await client.connect();
    if (!client.getCapabilities().includes("storage.getProgress")) throw new Error("Unavailable");
    const checkpoint = createCheckpointStorage(client.storage);
    let started = false;
    const result = await checkpoint.load(async (bytes) => {
      started = true;
      await startNative(bytes);
    });
    if (!started && result === "empty") await startNative(null);
    client.markReady();
  } catch {
    showFailure();
  }
}

startup();

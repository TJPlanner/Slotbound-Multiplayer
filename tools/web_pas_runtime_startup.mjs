// The regular opt-in artifact is read-only; the separate write tracer is test-only.
const status = document.createElement("div");
status.setAttribute("role", "alert");
document.body.prepend(status);
const writeStatus = document.createElement("div");
writeStatus.setAttribute("role", "status");
if (window.slotboundPasWriteSmoke || window.slotboundPasWritable) document.body.prepend(writeStatus);

function copySaveChunk(frame, message) {
  const encoded = message.slice("SLOTBOUND_PAS_SAVE_CHUNK ".length);
  if (!encoded || encoded.length > 8192 || encoded.length % 4 ||
      !/^[A-Za-z0-9+/]*={0,2}$/.test(encoded)) throw new Error("Invalid frame");
  const binary = atob(encoded);
  if (btoa(binary) !== encoded || frame.offset + binary.length > frame.bytes.length)
    throw new Error("Invalid frame");
  for (let i = 0; i < binary.length; i++) frame.bytes[frame.offset++] = binary.charCodeAt(i);
}

function routeSaveFrame(message, begin, chunk, end, reject) {
  if (!message.startsWith("SLOTBOUND_PAS_SAVE_")) return false;
  if (message.startsWith("SLOTBOUND_PAS_SAVE_BEGIN ")) begin(message);
  else if (message.startsWith("SLOTBOUND_PAS_SAVE_CHUNK ")) chunk(message);
  else if (message === "SLOTBOUND_PAS_SAVE_END") end();
  else reject();
  return true;
}

function createSaveReceiver() {
  let adapter, frame, held, pending = 0, latest = 0, blocked = false, fatal = "";
  const states = new Map();
  const summary = { level: 1, score: 0, playTimeSec: 0, milestones: [], leaderboards: [] };
  const show = () => {
    const items = [...states].map(([id, value]) => `${id} ${value}`);
    writeStatus.textContent = `Checkpoint: ${[...items, fatal].filter(Boolean).join("; ")}`;
  };
  function reject() {
    frame = null;
    fatal = blocked ? fatal : "error";
    if (window.slotboundPasWritable) { blocked = true; if (adapter) adapter.block(); }
    show();
  }
  function begin(message) {
    if (frame) return reject();
    const match = /^SLOTBOUND_PAS_SAVE_BEGIN ([1-9][0-9]*)$/.exec(message);
    const size = match && Number(match[1]);
    if (!adapter || blocked || pending >= 2 || !Number.isSafeInteger(size) || size > 48 * 1024 * 1024) {
      reject();
      return;
    }
    frame = { bytes: new Uint8Array(size), offset: 0 };
  }
  function chunk(message) {
    if (!frame) return;
    try { copySaveChunk(frame, message); } catch { reject(); }
  }
  function end() {
    if (!frame || frame.offset !== frame.bytes.length) return reject();
    const bytes = frame.bytes;
    frame = null;
    const sequence = ++latest;
    if (pending === 0) { states.clear(); fatal = ""; }
    for (const [id, value] of states) {
      if (id < sequence - 2 && value !== "pending") states.delete(id);
    }
    pending++;
    states.set(sequence, "pending");
    show();
    if (window.slotboundPasTestHoldUntilSecond && sequence === 1) {
      held = { bytes, sequence };
      return;
    }
    if (held) { dispatch(held.bytes, held.sequence); held = null; }
    dispatch(bytes, sequence);
  }
  function dispatch(bytes, sequence) {
    adapter.save(bytes, summary).then(result => {
      states.set(sequence, result?.status === "synced" || result?.status === "queued" ? result.status : "error");
      show();
    }, (error) => {
      const unknown = error?.message === "CHECKPOINT_UNKNOWN_OUTCOME";
      const conflict = error?.code === "SAVE_CONFLICT" || error?.message === "CHECKPOINT_CONFLICT";
      states.set(sequence, unknown ? "unknown-outcome" : conflict ? "conflict" : "error");
      if (unknown) { blocked = true; fatal = "unknown-outcome"; }
      if (conflict) { blocked = true; fatal = "conflict"; }
      if (!unknown && !conflict && window.slotboundPasWritable) {
        blocked = true; fatal = "error"; adapter.block();
      }
      show();
    }).finally(() => { pending--; });
  }
  return {
    ready(value) { adapter = value; },
    conflict() { blocked = true; fatal = "conflict"; if (adapter) adapter.conflict(); show(); },
    syncError() {
      fatal = "error";
      if (window.slotboundPasWritable) { blocked = true; if (adapter) adapter.block(); }
      show();
    },
    receive(message) {
      return routeSaveFrame(message, begin, chunk, end, reject);
    },
  };
}
const saves = createSaveReceiver();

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
      if (saves.receive(message)) return;
      if (message === "SLOTBOUND_PAS_RETURN_TO_MENU" && window.slotboundPasWritable) {
        const link = document.createElement("a");
        link.href = location.href;
        link.rel = "noreferrer";
        document.body.append(link);
        link.click();
        link.remove();
        return;
      }
      if (message === "SLOTBOUND_PAS_STARTUP_REJECTED" || message.startsWith("SLOTBOUND_WEB_ERROR")) {
        if (message === "SLOTBOUND_PAS_STARTUP_REJECTED") previous(message);
        fail();
        return;
      }
      previous(message);
      const request = /^SLOTBOUND_PAS_STARTUP_REQUEST (.+)$/.exec(message);
      if (request) {
        let phase = "data";
        try {
          if (bytes !== null) Module.FS_createDataFile(request[1], "data", bytes, true, true);
          phase = "observer";
          if (window.slotboundRuntimeTestObserver === true) {
            const directory = request[1].replace(/\/slotbound-pas-startup$/, "");
            // The test marker can survive a reload via IDBFS. Replace only this
            // marker; all other unlink errors still reject the handoff.
            try { Module.FS_unlink(`${directory}/slotbound-test-observer`); }
            catch (error) { if (error?.errno !== 44) throw error; }
            Module.FS_createDataFile(directory, "slotbound-test-observer", new Uint8Array(), true, true);
          }
          phase = "status";
          Module.FS_createDataFile(request[1], "status",
            new TextEncoder().encode(bytes === null ? "empty" : "present"), true, true);
        } catch (error) {
          console.log(`SLOTBOUND_PAS_STARTUP_REASON js-handoff-${phase}-${Number.isInteger(error?.errno) ? error.errno : "unknown"}`);
          fail();
        }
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
    const capabilities = client.getCapabilities();
    if (!capabilities.includes("storage.getProgress") ||
        (window.slotboundPasWritable && !capabilities.includes("storage.saveProgress"))) throw new Error("Unavailable");
    const checkpoint = createCheckpointStorage(client.storage);
    if ((window.slotboundPasWriteSmoke || window.slotboundPasWritable) && capabilities.includes("storage.saveProgress")) {
      client.storage.onSyncStatusChanged((event) => {
        if (event.slotId === "auto" && (event.status === "conflict" || event.status === "migration-required"))
          saves.conflict();
        else if (event.slotId === "auto" && event.status === "error") saves.syncError();
      });
      saves.ready(checkpoint);
    }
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

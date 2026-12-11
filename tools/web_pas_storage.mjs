// Standalone tracer; the caller connects the RuntimeClient before using its port.
import { decodeCheckpoint, encodeCheckpoint } from "./web_pas_codec.mjs";

const SLOT = "auto";
const SCHEMA = 1;

export function createCheckpointStorage(storage) {
  let state = "new";

  function requireReady() {
    if (state !== "ready") throw new Error("CHECKPOINT_STARTUP_REQUIRED");
  }

  async function load(restore) {
    if (state === "loading") throw new Error("CHECKPOINT_STARTUP_IN_PROGRESS");
    if (state === "ready") throw new Error("CHECKPOINT_ALREADY_STARTED");
    if (typeof restore !== "function") throw new Error("CHECKPOINT_RESTORE_REQUIRED");
    state = "loading";
    try {
      const saved = await storage.getProgress({ slotId: SLOT });
      if (saved !== null) {
        if (!saved || typeof saved !== "object" || Array.isArray(saved) ||
            saved.slotId !== SLOT) throw new Error("CHECKPOINT_INVALID_SLOT");
        if (saved.schemaVersion !== SCHEMA) throw new Error("CHECKPOINT_UNSUPPORTED_SCHEMA");
        const bytes = await decodeCheckpoint(saved.data);
        if (await restore(bytes) === false) throw new Error("CHECKPOINT_RESTORE_REJECTED");
      }
      state = "ready";
      return saved === null ? "empty" : "restored";
    } catch (error) {
      state = "new";
      throw error;
    }
  }

  async function save(bytes, summary) {
    requireReady();
    const data = await encodeCheckpoint(bytes);
    return storage.saveProgress({ slotId: SLOT, schemaVersion: SCHEMA, summary, data });
  }

  async function flush() {
    requireReady();
    return storage.flush();
  }

  return { load, save, flush };
}

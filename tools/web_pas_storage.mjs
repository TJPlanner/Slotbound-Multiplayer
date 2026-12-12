// Standalone tracer; the caller connects the RuntimeClient before using its port.
import { decodeCheckpoint, encodeCheckpoint } from "./web_pas_codec.mjs";

const SLOT = "auto";
const SCHEMA = 1;

export function createCheckpointStorage(storage) {
  let state = "new";
  let tail = Promise.resolve();
  let pending = 0;
  let conflicted = false;
  let unknownOutcome = false;
  let blocked = false;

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

  function conflict() {
    conflicted = true;
  }

  function requireWritable() {
    if (unknownOutcome) throw new Error("CHECKPOINT_UNKNOWN_OUTCOME");
    if (conflicted) throw new Error("CHECKPOINT_CONFLICT");
    if (blocked) throw new Error("CHECKPOINT_WRITE_BLOCKED");
  }

  function reportFailure(error) {
    if (["REQUEST_TIMEOUT", "CLIENT_DISCONNECTED", "REQUEST_ABORTED", "NOT_CONNECTED"].includes(error?.code)) {
      unknownOutcome = true;
      throw new Error("CHECKPOINT_UNKNOWN_OUTCOME", { cause: error });
    }
    if (error?.code === "SAVE_CONFLICT") conflict();
    throw error;
  }

  async function save(bytes, summary) {
    requireReady();
    requireWritable();
    if (!(bytes instanceof Uint8Array)) throw new Error("CHECKPOINT_INVALID_BYTES");
    if (bytes.byteLength > 48 * 1024 * 1024) throw new Error("CHECKPOINT_NATIVE_TOO_LARGE");
    if (pending >= 2) throw new Error("CHECKPOINT_QUEUE_FULL");
    const snapshot = bytes.slice();
    const savedSummary = structuredClone(summary);
    pending++;
    const operation = tail.then(async () => {
      requireWritable();
      const data = await encodeCheckpoint(snapshot);
      requireWritable();
      try {
        return await storage.saveProgress({ slotId: SLOT, schemaVersion: SCHEMA, summary: savedSummary, data });
      } catch (error) {
        reportFailure(error);
      }
    });
    tail = operation.catch(() => {}).then(() => { pending--; });
    return operation;
  }

  async function flush() {
    requireReady();
    requireWritable();
    return storage.flush();
  }

  return { load, save, flush, conflict, block() { blocked = true; } };
}

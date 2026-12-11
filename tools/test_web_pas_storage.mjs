import test from "node:test";
import assert from "node:assert/strict";
import { encodeCheckpoint } from "./web_pas_codec.mjs";
import { createCheckpointStorage } from "./web_pas_storage.mjs";

const bytes = Uint8Array.from([0, 255, 128, 13, 10, 0, 42]);
const summary = { level: 2, score: 17, playTimeSec: 8, milestones: [] };
const accept = () => {};

function fakePort(initial = null) {
  let saved = initial;
  const calls = { reads: [], writes: [], flushes: 0 };
  const result = { status: "queued" };
  const flushResult = { flushed: 1, pending: 2, conflicts: 3 };
  return {
    calls, result, flushResult,
    async getProgress(input) { calls.reads.push(input); return saved; },
    async saveProgress(input) { calls.writes.push(input); saved = input; return result; },
    async flush() { calls.flushes++; return flushResult; },
  };
}

test("empty startup, write and restore binary through a fresh adapter", async () => {
  const port = fakePort();
  const first = createCheckpointStorage(port);
  assert.equal(await first.load(() => assert.fail("empty slot must not restore")), "empty");
  assert.strictEqual(await first.save(bytes, summary), port.result);
  assert.deepEqual(port.calls.reads, [{ slotId: "auto" }]);
  const input = port.calls.writes[0];
  assert.deepEqual(Object.keys(input).sort(), ["data", "schemaVersion", "slotId", "summary"]);
  assert.equal(input.slotId, "auto");
  assert.equal(input.schemaVersion, 1);
  assert.strictEqual(input.summary, summary);
  assert.equal(input.data.codec, "gzip-base64-v1");
  const second = createCheckpointStorage(port);
  assert.equal(await second.load(async (restored) => assert.deepEqual(restored, bytes)), "restored");
  assert.deepEqual(port.calls.reads, [{ slotId: "auto" }, { slotId: "auto" }]);
  port.result.status = "synced";
  assert.strictEqual(await second.save(bytes, summary), port.result);
  assert.equal(port.result.status, "synced");
  assert.strictEqual(await second.flush(), port.flushResult);
});

test("startup is exclusive, awaits native restore, and cannot reload after success", async () => {
  const data = await encodeCheckpoint(bytes);
  const port = fakePort({ slotId: "auto", schemaVersion: 1, data });
  const adapter = createCheckpointStorage(port);
  let release;
  let started;
  const restoring = new Promise((resolve) => { started = resolve; });
  const gate = new Promise((resolve) => { release = resolve; });
  const loading = adapter.load(async () => { started(); await gate; });
  await restoring;
  await assert.rejects(adapter.load(accept), /CHECKPOINT_STARTUP_IN_PROGRESS/);
  await assert.rejects(adapter.save(bytes, summary), /CHECKPOINT_STARTUP_REQUIRED/);
  await assert.rejects(adapter.flush(), /CHECKPOINT_STARTUP_REQUIRED/);
  release();
  assert.equal(await loading, "restored");
  await assert.rejects(adapter.load(accept), /CHECKPOINT_ALREADY_STARTED/);
  assert.equal(port.calls.reads.length, 1);
  assert.equal(port.calls.writes.length, 0);
  assert.equal(port.calls.flushes, 0);
});

test("invalid startup and native rejection never allow writes or flush", async (t) => {
  const data = await encodeCheckpoint(bytes);
  const nativeError = new Error("native rejected");
  const readError = new Error("read failed");
  const cases = [
    ["read error", null, accept, readError],
    ["undefined is not empty", undefined, accept, /CHECKPOINT_INVALID_SLOT/],
    ["wrong slot", { slotId: "slot_1", schemaVersion: 1, data }, accept, /CHECKPOINT_INVALID_SLOT/],
    ["unsupported schema", { slotId: "auto", schemaVersion: 2, data }, accept, /CHECKPOINT_UNSUPPORTED_SCHEMA/],
    ["corrupt data", { slotId: "auto", schemaVersion: 1, data: { codec: "gzip-base64-v1", payload: "!!!!" } }, accept, /CHECKPOINT_INVALID_BASE64/],
    ["native rejection", { slotId: "auto", schemaVersion: 1, data }, async () => { throw nativeError; }, nativeError],
    ["native false", { slotId: "auto", schemaVersion: 1, data }, () => false, /CHECKPOINT_RESTORE_REJECTED/],
  ];
  for (const [name, saved, restore, expected] of cases) {
    await t.test(name, async () => {
      const port = fakePort(saved);
      if (name === "read error") port.getProgress = async () => { throw readError; };
      if (name === "undefined is not empty") port.getProgress = async () => undefined;
      const adapter = createCheckpointStorage(port);
      await assert.rejects(adapter.load(restore), expected);
      await assert.rejects(adapter.save(bytes, summary), /CHECKPOINT_STARTUP_REQUIRED/);
      await assert.rejects(adapter.flush(), /CHECKPOINT_STARTUP_REQUIRED/);
      assert.equal(port.calls.writes.length, 0);
      assert.equal(port.calls.flushes, 0);
    });
  }
});

test("failed startup may be attempted again, but success cannot be reset", async () => {
  const port = fakePort();
  let reads = 0;
  port.getProgress = async () => {
    if (++reads === 1) throw new Error("offline");
    return null;
  };
  const adapter = createCheckpointStorage(port);
  await assert.rejects(adapter.load(accept), /offline/);
  assert.equal(await adapter.load(accept), "empty");
  await assert.rejects(adapter.load(accept), /CHECKPOINT_ALREADY_STARTED/);
  assert.equal(reads, 2);
});

test("SDK conflict, oversize and flush failures propagate unchanged", async () => {
  const port = fakePort();
  const adapter = createCheckpointStorage(port);
  await adapter.load(accept);
  for (const code of ["SAVE_CONFLICT", "SAVE_TOO_LARGE"]) {
    const error = Object.assign(new Error(code), { code });
    port.saveProgress = async () => { throw error; };
    await assert.rejects(adapter.save(bytes, summary), (actual) => actual === error);
  }
  const failure = new Error("flush failed");
  port.flush = async () => { throw failure; };
  await assert.rejects(adapter.flush(), (actual) => actual === failure);
});

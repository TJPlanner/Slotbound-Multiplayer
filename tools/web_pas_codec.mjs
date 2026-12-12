// Standalone codec for the unchanged native Save bytes; not loaded by previews.
const CODEC = "gzip-base64-v1";
const MAX_NATIVE = 48 * 1024 * 1024;
const MAX_ENCODED = 64 * 1024;

function fail(code) {
  throw new Error(code);
}

function makeStream(name) {
  if (typeof globalThis[name] !== "function") fail("CHECKPOINT_STREAM_UNSUPPORTED");
  try {
    return new globalThis[name]("gzip");
  } catch {
    fail("CHECKPOINT_STREAM_UNSUPPORTED");
  }
}

async function collect(stream, limit, overflowCode) {
  const reader = stream.getReader();
  const chunks = [];
  let length = 0;
  try {
    while (true) {
      const { value, done } = await reader.read();
      if (done) break;
      length += value.length;
      if (length > limit) {
        await reader.cancel().catch(() => {});
        fail(overflowCode);
      }
      chunks.push(value);
    }
  } finally {
    reader.releaseLock();
  }
  const result = new Uint8Array(length);
  let offset = 0;
  for (const chunk of chunks) {
    result.set(chunk, offset);
    offset += chunk.length;
  }
  return result;
}

function toBase64(bytes) {
  let binary = "";
  for (let i = 0; i < bytes.length; i += 8192) {
    binary += String.fromCharCode(...bytes.subarray(i, i + 8192));
  }
  return btoa(binary);
}

function fromBase64(payload) {
  if (payload.length > MAX_ENCODED) fail("CHECKPOINT_ENCODED_TOO_LARGE");
  if (!payload || payload.length % 4 !== 0 ||
      !/^[A-Za-z0-9+/]*={0,2}$/.test(payload)) {
    fail("CHECKPOINT_INVALID_BASE64");
  }
  let binary;
  try {
    binary = atob(payload);
  } catch {
    fail("CHECKPOINT_INVALID_BASE64");
  }
  if (btoa(binary) !== payload) fail("CHECKPOINT_INVALID_BASE64");
  return Uint8Array.from(binary, (char) => char.charCodeAt(0));
}

export async function encodeCheckpoint(bytes) {
  if (!(bytes instanceof Uint8Array)) fail("CHECKPOINT_INVALID_BYTES");
  if (bytes.byteLength > MAX_NATIVE) fail("CHECKPOINT_NATIVE_TOO_LARGE");
  const stream = new Blob([bytes]).stream().pipeThrough(makeStream("CompressionStream"));
  const compressed = await collect(stream, MAX_ENCODED * 3 / 4, "CHECKPOINT_ENCODED_TOO_LARGE");
  return { codec: CODEC, payload: toBase64(compressed) };
}

export async function decodeCheckpoint(data) {
  if (!data || typeof data !== "object" || Array.isArray(data) ||
      typeof data.codec !== "string" || typeof data.payload !== "string") {
    fail("CHECKPOINT_INVALID_SHAPE");
  }
  if (data.codec !== CODEC) fail("CHECKPOINT_UNSUPPORTED_CODEC");
  const compressed = fromBase64(data.payload);
  const decompressor = makeStream("DecompressionStream");
  try {
    const stream = new Blob([compressed]).stream().pipeThrough(decompressor);
    return await collect(stream, MAX_NATIVE, "CHECKPOINT_NATIVE_TOO_LARGE");
  } catch (error) {
    if (error.message === "CHECKPOINT_NATIVE_TOO_LARGE") throw error;
    fail("CHECKPOINT_INVALID_GZIP");
  }
}

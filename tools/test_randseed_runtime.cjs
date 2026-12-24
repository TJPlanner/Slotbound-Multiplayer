const assert = require('node:assert/strict');
const { readFileSync } = require('node:fs');
const { join } = require('node:path');
const { test } = require('node:test');
const { runInNewContext } = require('node:vm');

const createRuntime = runInNewContext(`${readFileSync(join(__dirname, 'randseed_runtime.js'), 'utf8')}\ncreateRandseedRuntime`, { URL });
const origin = 'https://shell.example';
const gameId = 'slotbound-test';
const protocol = 'randseed-player-runtime';

function fixture({ framed = true, ids = [gameId], origins = [origin] } = {}) {
  const sent = [];
  let receive;
  let timer;
  let muteFile;
  let time = 0;
  let connections = 0;
  const gameWindow = {
    performance: { now: () => time },
    addEventListener(type, listener) { assert.equal(type, 'message'); receive = listener; },
    setInterval(callback, delay) { assert.equal(delay, 1000); timer = callback; return 1; },
    clearInterval(id) { assert.equal(id, 1); timer = null; },
  };
  const host = framed ? {
    postMessage(message, target) { sent.push({ message: JSON.parse(JSON.stringify(message)), target }); },
  } : gameWindow;
  const document = { head: { querySelectorAll: selector => (selector.includes('game-id') ? ids : origins).map(content => ({ content })) } };
  const runtime = createRuntime(gameWindow, host, document, () => { connections++; });
  runtime.mountAudio({ FS_createDataFile(parent, name, data, read, write, canOwn) {
    assert.deepEqual([parent, name, read, write, canOwn], ['/', 'slotbound-host-mute', true, false, true]);
    muteFile = data;
  } });
  return {
    sent, runtime,
    connections: () => connections,
    audio: () => String.fromCharCode(muteFile[0]),
    tick: () => timer?.(),
    advance(ms) { time += ms; },
    reply(message, event = {}) { receive({ source: host, origin, data: { protocol, version: 1, ...message }, ...event }); },
  };
}

const init = (muted, id = gameId) => ({ type: 'RANDSEED_RUNTIME_INIT', gameId: id, state: { sound: { muted } } });
const changed = (muted, fields) => ({ type: 'RANDSEED_RUNTIME_EVENT', event: 'state.changed', state: { sound: { muted } }, ...fields });

test('trusted host gets the canonical handshake, viewport and one ready event after the actual menu', () => {
  const f = fixture();
  assert.equal(f.audio(), '1');
  assert.equal(f.connections(), 0);
  assert.deepEqual(f.sent, [{ target: origin, message: {
    type: 'RANDSEED_RUNTIME_READY', protocol, version: 1, gameId, readinessMode: 'document',
  } }]);
  f.reply(init(false));
  f.reply(init(false));
  f.tick();
  assert.equal(f.audio(), '0');
  assert.equal(f.connections(), 1);
  assert.deepEqual(f.sent.at(-1), { target: origin, message: {
    type: 'RANDSEED_RUNTIME_VIEWPORT', protocol, version: 1, gameId,
    viewport: { designWidth: 1280, designHeight: 720, resizeMode: 'responsive' },
  } });
  f.runtime.markReady();
  f.runtime.markReady();
  assert.deepEqual(f.sent.at(-1), { target: origin, message: { type: 'RANDSEED_RUNTIME_GAME_READY', protocol, version: 1, gameId } });
  assert.equal(f.sent.length, 3);
});

test('state cannot change before valid INIT or through a wrong origin, frame, game ID, version or data shape', () => {
  const f = fixture();
  f.reply(changed(false));
  f.reply(init(false, 'wrong-id'));
  f.reply(init(false), { origin: 'https://other.example' });
  f.reply(init(false), { source: {} });
  f.reply({ ...init(false), version: 2 });
  f.reply({ ...init(false), protocol: 'other-protocol' });
  f.reply({ ...init(false), state: { sound: { muted: false }, extra: true } });
  f.reply(init('false'));
  assert.equal(f.sent.length, 1);
  assert.equal(f.audio(), '1');
  assert.equal(f.connections(), 0);
  f.reply(init(true));
  assert.equal(f.connections(), 1);
  f.reply(changed(false), { origin: 'https://other.example' });
  f.reply(changed(false), { source: {} });
  f.reply(changed(false, { gameId: 'wrong-id' }));
  f.reply(changed(false, { version: 2 }));
  f.reply(changed('false'));
  f.reply(changed(false, { state: { sound: { muted: false, extra: true } } }));
  assert.equal(f.audio(), '1');
  f.reply(changed(false));
  assert.equal(f.audio(), '0');
  f.reply(changed(true, { gameId }));
  assert.equal(f.audio(), '1');
});

test('handshake retry stops after six tries and a late valid host can still receive game readiness', () => {
  const f = fixture();
  f.runtime.markReady();
  for (let i = 0; i < 10; i++) f.tick();
  assert.equal(f.sent.length, 6);
  assert.ok(f.sent.every(({ message }) => message.type === 'RANDSEED_RUNTIME_READY'));
  assert.equal(f.audio(), '1');
  f.reply(init(false));
  assert.equal(f.audio(), '0');
  assert.equal(f.sent.at(-1).message.type, 'RANDSEED_RUNTIME_GAME_READY');
});

test('loading reports contain monotonic archive bytes, are throttled and stop on menu readiness', () => {
  const f = fixture();
  const report = f.runtime.reportLoadingProgress;
  assert.equal(report(10, 100), true);
  assert.equal(f.sent.length, 1);
  f.reply(init(false));
  assert.equal(report(20, 100), true);
  assert.equal(report(30, 100), true);
  assert.equal(report(29, 100), false);
  assert.equal(report(40, 101), false);
  assert.equal(report(101, 100), false);
  assert.equal(report(44.5, 100), false);
  assert.equal(report(45, Number.NaN), false);
  f.advance(500);
  assert.equal(report(60, 100), true);
  assert.equal(report(100, 100), true);
  f.runtime.markReady();
  assert.equal(report(101, 200), false);
  const reports = f.sent.filter(({ message }) => message.type === 'RANDSEED_RUNTIME_LOADING_PROGRESS');
  assert.deepEqual(reports.map(({ message }) => [message.loadedBytes, message.totalBytes]), [[20, 100], [60, 100], [100, 100]]);
  assert.ok(reports.every(({ target, message }) => target === origin && message.gameId === gameId));
  assert.equal(f.sent.at(-1).message.type, 'RANDSEED_RUNTIME_GAME_READY');
});

test('standalone and ambiguous or invalid host metadata preserve local audio and send nothing', () => {
  for (const context of [
    { framed: false }, { ids: [] }, { ids: [gameId, gameId] }, { ids: [' invalid'] },
    { origins: [] }, { origins: [origin, origin] }, { origins: ['null'] },
    { origins: [`${origin}/path`] }, { origins: [`${origin}/`] }, { origins: ['https://user:sensitive@shell.example'] },
  ]) {
    const f = fixture(context);
    assert.equal(f.runtime.reportLoadingProgress(20, 100), true);
    f.runtime.markReady();
    f.tick();
    assert.deepEqual(f.sent, []);
    assert.equal(f.audio(), '0');
    assert.equal(f.connections(), 0);
  }
});

test('the locked npm SDK host interoperates with the release bridge', async () => {
  const { verifyReleaseBridge } = await import('../test/randseed/version-build.test.mjs');
  verifyReleaseBridge(assert, createRuntime);
});

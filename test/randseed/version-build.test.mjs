import { readFileSync } from 'node:fs';
import { runInNewContext } from 'node:vm';
import { MAX_RUNTIME_FRAME_WIDTH } from '@randseed/game-sdk';
import { createGameRuntimeState, RuntimeHostBridge } from '@randseed/game-sdk/internal/host';

const gameId = 'slotbound-test';
const hostOrigin = 'https://shell.example';
const gameOrigin = 'https://game.example';

function createGameFixture(createRuntime, onConnected) {
  const fromGame = [];
  let receive;
  let muteFile;
  const shell = { postMessage(data, target) { fromGame.push({ data, target }); } };
  const game = {
    performance: { now: () => 0 },
    addEventListener(type, listener) { if (type === 'message') receive = listener; },
    setInterval: () => 1,
    clearInterval() {},
  };
  const document = {
    head: {
      querySelectorAll: selector => [{ content: selector.includes('game-id') ? gameId : hostOrigin }],
    },
  };
  const runtime = createRuntime(game, shell, document, onConnected);
  runtime.mountAudio({ FS_createDataFile(parent, name, bytes) { muteFile = bytes; } });
  return {
    fromGame,
    muteFile,
    runtime,
    receive(data) { receive({ source: shell, origin: hostOrigin, data }); },
  };
}

function exchangeMessages(assert, game, host) {
  while (host.pending.length || game.fromGame.length) {
    for (const { data, target } of host.pending.splice(0)) {
      assert.equal(target, gameOrigin);
      game.receive(data);
    }
    for (const { data, target } of game.fromGame.splice(0)) {
      assert.equal(target, hostOrigin);
      host.receive(data);
    }
  }
}

function createHostFixture(callbacks) {
  const pending = [];
  const frameWindow = { postMessage(data, target) { pending.push({ data, target }); } };
  let receive;
  const window = {
    addEventListener(type, listener) { if (type === 'message') receive = listener; },
    removeEventListener(type, listener) {
      if (type === 'message' && listener === receive) receive = undefined;
    },
  };
  const options = {
    frame: { contentWindow: frameWindow }, gameId, runtimeOrigin: gameOrigin,
    initialState: createGameRuntimeState(false), capabilities: [],
    onReadinessModeChange(mode) { callbacks.push(mode); },
    onViewportChange(viewport) { callbacks.push(viewport); },
    onLoadingProgress(progress) { callbacks.push(progress); },
    onGameReady() { callbacks.push('ready'); },
  };
  return {
    pending,
    window,
    options,
    receive(data) { receive({ source: frameWindow, origin: gameOrigin, data }); },
  };
}

export function verifyReleaseBridge(assert, createRuntime) {
  const callbacks = [];
  const host = createHostFixture(callbacks);
  const savedWindow = Object.getOwnPropertyDescriptor(globalThis, 'window');
  globalThis.window = host.window;
  let bridge;
  try {
    bridge = new RuntimeHostBridge(host.options);
    bridge.start();
    const game = createGameFixture(createRuntime, () => callbacks.push('connected'));
    assert.equal(game.muteFile[0], 49);
    exchangeMessages(assert, game, host);
    assert.equal(game.muteFile[0], 48);
    bridge.setState(createGameRuntimeState(true));
    exchangeMessages(assert, game, host);
    assert.equal(game.muteFile[0], 49);
    assert.equal(game.runtime.reportLoadingProgress(20, 100), true);
    assert.equal(game.runtime.reportLoadingProgress(100, 100), true);
    assert.equal(callbacks.includes('ready'), false);
    game.runtime.markReady();
    game.runtime.markReady();
    exchangeMessages(assert, game, host);
    assert.deepEqual(callbacks, [
      'document', 'connected',
      { designWidth: MAX_RUNTIME_FRAME_WIDTH, designHeight: 720, resizeMode: 'responsive' },
      { loadedBytes: 20, totalBytes: 100 }, { loadedBytes: 100, totalBytes: 100 }, 'ready',
    ]);
  } finally {
    try {
      bridge?.stop();
    } finally {
      if (savedWindow) Object.defineProperty(globalThis, 'window', savedWindow);
      else delete globalThis.window;
    }
  }
}

export default function verifyVersionBuild({ assert }) {
  const release = readFileSync(new URL('../../dist/index.html', import.meta.url), 'utf8');
  const source = readFileSync(new URL('../../tools/randseed_runtime.js', import.meta.url), 'utf8');
  assert.ok(release.includes(`<script>${source}</script>`), 'Release includes the game communication bridge');
  const createRuntime = runInNewContext(`${source}\ncreateRandseedRuntime`, { URL });
  verifyReleaseBridge(assert, createRuntime);
}

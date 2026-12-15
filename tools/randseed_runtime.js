// Player Shell runtime protocol v1 for readiness, archive progress, viewport and sound state.
function randseedRuntimeContext(gameWindow, host, document) {
  if (!host || host === gameWindow || !document.head) return null;
  const ids = document.head.querySelectorAll('meta[name="randseed-game-id" i]');
  const origins = document.head.querySelectorAll('meta[name="randseed-host-origin" i]');
  if (ids.length !== 1 || origins.length !== 1) return null;
  const gameId = ids[0].content;
  const hostOrigin = origins[0].content;
  if (!/^[A-Za-z0-9_-]{1,64}$/.test(gameId)) return null;
  try {
    const parsed = new URL(hostOrigin);
    if ((parsed.protocol !== 'http:' && parsed.protocol !== 'https:') || parsed.origin !== hostOrigin) return null;
  } catch {
    return null;
  }
  return { gameId, hostOrigin };
}

function randseedMutedState(state) {
  if (!state || typeof state !== 'object' || Array.isArray(state) || Object.keys(state).length !== 1) return;
  const sound = state.sound;
  if (!sound || typeof sound !== 'object' || Array.isArray(sound) || Object.keys(sound).length !== 1) return;
  if (typeof sound.muted === 'boolean') return sound.muted;
}

function retryRandseedReady(gameWindow, connect) {
  let attempts = 1;
  connect();
  const timer = gameWindow.setInterval(() => {
    connect();
    if (++attempts === 6) gameWindow.clearInterval(timer);
  }, 1000);
  return () => gameWindow.clearInterval(timer);
}

function randseedLoadingProgress(clock, send) {
  let lastLoaded = 0;
  let archiveSize;
  let lastSent = -Infinity;
  return (loadedBytes, totalBytes, connected) => {
    if (!Number.isSafeInteger(loadedBytes) || !Number.isSafeInteger(totalBytes)
      || loadedBytes <= lastLoaded || loadedBytes > totalBytes || (archiveSize && archiveSize !== totalBytes)) return false;
    archiveSize = totalBytes;
    lastLoaded = loadedBytes;
    const time = clock();
    if (connected && (loadedBytes === totalBytes || time - lastSent >= 500)) {
      lastSent = time;
      send({ loadedBytes, totalBytes });
    }
    return true;
  };
}

function createRandseedRuntime(gameWindow, host, document, onConnected) {
  const context = randseedRuntimeContext(gameWindow, host, document);
  const audible = '0'.charCodeAt(0);
  const mutedByte = '1'.charCodeAt(0);
  // Trusted hosted launches are silent until the Shell provides its current state.
  const muteByte = new Uint8Array([context ? mutedByte : audible]);
  let connected = false;
  let menuReady = false;
  let readySent = false;
  let stopRetry;
  const progress = randseedLoadingProgress(() => gameWindow.performance.now(), fields => send('RANDSEED_RUNTIME_LOADING_PROGRESS', fields));

  function send(type, fields = {}) {
    host.postMessage({ type, protocol: 'randseed-player-runtime', version: 1, gameId: context.gameId, ...fields }, context.hostOrigin);
  }

  function publishGameReady() {
    if (!connected || !menuReady || readySent) return;
    readySent = true;
    send('RANDSEED_RUNTIME_GAME_READY');
  }

  function receive(event) {
    if (event.source !== host || event.origin !== context.hostOrigin) return;
    const message = event.data;
    if (!message || typeof message !== 'object' || Array.isArray(message) || message.protocol !== 'randseed-player-runtime' || message.version !== 1) return;
    const muted = randseedMutedState(message.state);
    if (muted === undefined) return;
    if (!connected && message.type === 'RANDSEED_RUNTIME_INIT' && message.gameId === context.gameId) {
      muteByte[0] = muted ? mutedByte : audible;
      connected = true;
      stopRetry();
      send('RANDSEED_RUNTIME_VIEWPORT', { viewport: { designWidth: 1280, designHeight: 720, resizeMode: 'responsive' } });
      publishGameReady();
      onConnected?.();
    } else if (connected && message.type === 'RANDSEED_RUNTIME_EVENT' && message.event === 'state.changed'
      && (!('gameId' in message) || message.gameId === context.gameId)) {
      muteByte[0] = muted ? mutedByte : audible;
    }
  }

  if (context) {
    gameWindow.addEventListener('message', receive);
    // Let the Shell reveal our loading screen on its trusted document probe.
    stopRetry = retryRandseedReady(gameWindow, () => send('RANDSEED_RUNTIME_READY', { readinessMode: 'document' }));
  }

  return {
    mountAudio(module) {
      // The pinned love.js MEMFS retains this one-byte buffer when canOwn is true.
      module.FS_createDataFile('/', 'slotbound-host-mute', muteByte, true, false, true);
    },
    reportLoadingProgress(loaded, total) { return !menuReady && progress(loaded, total, connected); },
    markReady() { menuReady = true; publishGameReady(); },
  };
}

// LÖVE selects the run; the pinned Emscripten public FS API installs bytes in
// its existing ephemeral save mount. No browser audio engine is involved.
(() => {
  const assets = __STAGE_ASSETS__;
  const pending = new Map();
  const installed = new Set();
  let active;
  const previousPrint = Module.print || console.log.bind(console);

  function select(stage, directory) {
    active = { stage, directory };
    if (installed.has(stage)) return;
    console.log(`SLOTBOUND_STAGE_MUSIC_PENDING ${stage}`);
    if (pending.has(stage)) return;
    const owner = active;
    const request = fetch(assets[stage - 1])
      .then((response) => {
        if (!response.ok) throw new Error(`HTTP ${response.status}`);
        return response.arrayBuffer();
      })
      .then((bytes) => {
        if (active !== owner) return;
        Module.FS_createDataFile(owner.directory, `slotbound-stage${stage}.mp3`,
          new Uint8Array(bytes), true, true);
        installed.add(stage);
        console.log(`SLOTBOUND_STAGE_MUSIC_INSTALLED ${stage}`);
      })
      .catch((error) => console.log(`SLOTBOUND_STAGE_MUSIC_FAILED ${stage} ${error.message}`))
      .finally(() => {
        pending.delete(stage);
        if (active && active.stage === stage && active !== owner && !installed.has(stage)) {
          select(active.stage, active.directory);
        }
      });
    pending.set(stage, request);
  }

  Module.print = (message) => {
    previousPrint(message);
    const selection = /^SLOTBOUND_STAGE_MUSIC_SELECT ([1-6]) (.+)$/.exec(message);
    if (selection) select(Number(selection[1]), selection[2]);
    if (message === "SLOTBOUND_STAGE_MUSIC_CANCEL") active = undefined;
  };
})();

# Slotbound 二次开发源码工程（LÖVE 11.5 / LuaJIT 2.1）

面向二次开发、调试与独立发行的 **Slotbound（v1.0.4 HOTFIX 2）** 模块化原生源码工程，基于 **LÖVE 11.5 (Windows x64) + LuaJIT 2.1 + ANGLE (Direct3D 11)**，内置完整运行库与原生 C 概率库源码，克隆后零配置即可直接运行、修改、编译与打包独立 Windows `.exe`。

## 工程核心特点

- **480 个独立模块化原生 Lua 源码**（11.90 MB / 488,880 行）：完整拆解原 8 个巨型合并文件为 **411 个独立子模块**（`effects/` 134、`combat/` 104、`unit_abilities/` 61、`projectiles/` 39、`enemy_skills/` 30、`widgets/` 27、`flow/` 11、`screen/` 5）+ 聚合入口；`0 goto`、`0` 装盒表、`0` 残留机器变量。
- **高可读性语义命名 + 20 核心模块精修**：全工程已完成静态数据流语义命名，其中 20 个高频核心玩法与基础设施模块（`machines`、`power`、`luck`、`slot`、`sim`、`promotion`、`run_save`、`discovery`、`postprocess`、`alpha_ray_glow`、`data/faction`、`data/safe_lua_table`、`data/font_resolver`、`release_integrity`、`conf`、`unit_abilities/arrow_rain`、`projectiles/arrow_rain`、`combat/chain_casting`、`combat/bounty`、`combat/shield_break`）已完成作用域级精修与中文架构注释。
- **原生 C 概率与保底库**：`native/slotbound_luck.c` 完整实现 9 个 `SbLuck*` / `SbPity*` 导出函数，支持通过脚本一键重编译至 `project/native/slotbound_luck.dll`。
- **开箱即用二开工具链**：
  - 内置 LÖVE 11.5 x64 + ANGLE 运行库（`runtime/love-11.5-win64/`），clone 后直接启动，兼容任意英文或中文路径；
  - 内置 `project/.luarc.json`（LuaLS 智能补全与跳转）、`.vscode/tasks.json`（VS Code 一键启动/编译/验收/打包）；
  - 内置可选 `F1~F5` 调试 HUD（`project/src/dev_tools.lua`，默认关闭零开销，传 `-Dev` 开启）与集中开发开关（`project/src/dev_config.lua`）；
  - 内置独立打包脚本（`tools/package_release.ps1`），一键融合输出可分发的 `dist/Slotbound.exe`。

## 快速上手

在仓库根目录打开 PowerShell：

```powershell
.\run.ps1                                       # 启动纯净游戏窗口
.\run.ps1 -Console                              # 带控制台日志窗口启动
.\run.ps1 -Console -Dev                         # 带控制台 + F1~F5 二开调试 HUD 启动
.\verify.ps1                                    # 480 文件编译检查 + 2,000 帧实机集成验收
.\tools\build_native.ps1                        # 重编译原生概率/保底库 (project/native/slotbound_luck.dll)
.\tools\package_release.ps1 -DisableDevSwitches # 一键打包独立 Windows 发行版至 dist/Slotbound.exe
```

> 使用 VS Code 打开仓库后，直接按 `Ctrl+Shift+B` 即可触发默认的“控制台 + 调试 HUD”启动任务。

## Browser menu preview

From the repository root, build and serve the local static preview:

```sh
python3 tools/build_web_menu.py
python3 -m http.server 8000 --bind 127.0.0.1 --directory dist/web-menu
```

Open `http://127.0.0.1:8000/`. The build uses the pinned, single-threaded
love.js 11.4.1 compatibility runtime and does not need cross-origin isolation.
If the package registry is unavailable, pass `--runtime-tarball` with the
matching npm archive. The static artifact includes the menu and game assets;
gameplay and persistent saves are disabled in this preview. The Windows build
still requires the native luck library and uses its existing startup and save
paths.

To check the real Settings interaction inside a local cross-origin iframe,
make Playwright and its Chromium browser available, then run
`node --test tools/verify_web_menu.cjs` after building.

### Local solo preview

```sh
python3 tools/build_web_menu.py --solo
python3 -m http.server 8000 --bind 127.0.0.1 --directory dist/web-solo
```

This opt-in build enables the original local game loop with a portable Lua
luck and pity backend. It does not connect to a server, persist progress, or
preload desktop gameplay audio. The default build remains menu-only.
The in-canvas Pause button opens the normal pause overlay. Continue or Escape
resumes. Returning to the menu is locked during battle; between battles the
confirmation warns that progress will not be saved.

The solo build keeps the six stage MP3s as unchanged, SHA-256-named files in
`stage-music/`, rather than in the startup game archive. A committed stage
selection requests only its music; the run starts while it is pending. A
failed request leaves the run silent and a later selection retries. Pending,
failure and LÖVE source acceptance are reported in the browser console.
Serve the complete output directory from the same origin; the build prints
startup game-data bytes and aggregate published bytes separately. The split
does not reduce total published audio bytes. Menu-only and desktop are unchanged.

### RandSeed browser build

Use Node.js, npm, and Python 3 to build the playable solo preview for RandSeed:

```sh
npm ci
npm run build
python3 -m http.server 8000 --bind 127.0.0.1 --directory dist
```

The RandSeed workflow runs this build and uses `dist/index.html` and its
relative browser assets. The release connects through Slotbound's existing
communication bridge. The npm lockfile pins `@randseed/game-sdk` for the
compatibility checks and PAS previews. To check compatibility with the npm-locked
`RuntimeHostBridge`, run `node --test tools/test_randseed_runtime.cjs` after
`npm ci`. The opt-in PAS previews use the npm SDK's `RuntimeClient` directly.

Run the RandSeed CLI preflight from the root of a trusted checkout on Linux
with Node.js 22 or 24. It builds committed HEAD and runs the SDK compatibility
scenario against the built release.

```sh
npx --yes @randseed/cli@0.2.4 preflight --json
```

The game canvas keeps a 16:9 aspect ratio and fits the available Player Shell
area. Slotbound's loading screen shows each startup
stage and reports the measured archive download when an intermediate byte
count is available. Cached launches advance through the same stages without
a download percentage. The loading screen is part of the first document, and
the required engine scripts download together after the document loads. A
completed Connected stage appears when the Player Shell handshake succeeds.
The RandSeed build goes from this loader to the interactive menu without the
desktop logo animation, and its menu omits the Discord link. The menu
soundtrack comes from the same game archive.
The menu opens even if audio is unavailable. Your browser may require an
interaction with the game before playing audio. The Player Shell fullscreen
and mute controls apply to the game. Host mute covers music and sound effects
and restores the game's current volume when cleared. The browser version
supports local solo play.
Online multiplayer and persistent saves are disabled.
Generated files are ignored by Git. Keep the contents of `dist` together.
Use a clean checkout or move existing Windows or local preview outputs out of
`dist` before building. You can rerun the build in its own output directory.

To compare the Lua backend with the C reference, run
`python3 tools/verify_web_luck.py` on Linux with `cc` and `lua5.1` installed
(override either command with `CC` or `LUA`). To exercise the first Nudge wave
in Chromium, build the separate test artifact and run:

```sh
python3 tools/build_web_menu.py --solo-smoke
SLOTBOUND_WEB_SOLO_SMOKE=1 node --test tools/verify_web_menu.cjs
```

In the browser tutorial, left-click the Archer to pin its traits panel, then
hover the glowing trait icon until the tutorial advances.

The smoke uses Chromium input through Play, Campaign, Stage 1 and difficulty
selection, starts the tutorial, spins for the Archer and Warrior, hovers a
unit and moves both into formation to reach the drawn first Ready prompt. It
clicks Ready, observes the first wave victory, acknowledges the reward, spins
for a Spearman and uses the guided Nudge and Absorb controls to reach the drag
step with the same roster. The rest of the full tutorial is not verified.
Afterwards a separate guided absorb fixture seeds an Archer and Spearman at the drag step,
then uses real pointer input to drag and confirm the absorb, pin the Archer
panel and hover the trait. It then seeds another Stage 1 run and uses Lua input
handlers to start the first wave. Chromium tests pausing, resuming, the battle
return lock, and cancel/confirm return between battles. Its test hook is not
in either normal artifact.

For the focused native checkpoint tracer:

```sh
SLOTBOUND_WEB_SOLO_SMOKE=1 node --test --test-name-pattern='native checkpoint round trip' tools/verify_web_menu.cjs
```

For the separate native startup handoff tracer:

```sh
python3 tools/build_web_menu.py --solo-pas-startup-smoke
SLOTBOUND_WEB_PAS_STARTUP_SMOKE=1 node --test --test-name-pattern='browser native startup restore' tools/verify_web_menu.cjs
node --test tools/test_web_pas_storage.mjs
```

The browser tests for the read-only RuntimeClient startup preview and the
write tracer use the Play Worker document channel. Set
`RANDSEED_RUNTIME_CHANNEL` to the absolute path of
`worker/src/runtime-channel.js` in a trusted Gamecreator checkout before
running those tests.

```sh
python3 tools/build_web_menu.py --solo-pas-runtime
SLOTBOUND_WEB_PAS_RUNTIME=1 node --test --test-name-pattern='RuntimeClient PAS startup' tools/verify_web_menu.cjs
node --test tools/test_web_pas_storage.mjs
```

Run `npm ci` before building this preview. For offline builds, pass
`--runtime-tarball` for love.js and `--sdk-tarball` with the SDK npm archive
that matches `package-lock.json`. This artifact reads
and restores the auto slot before reporting ready; writes remain disabled.
Rejected native startup ends before menu initialization and offers reload and
retry. The browser test retries malformed data with a valid second read.
It also seeds a pre-existing test observer marker on retry, exercising the
IDBFS reload race without changing the saved checkpoint.
Deployment, live PAS, write synchronization, Private Preview and mobile remain
unverified. Normal menu, solo and startup-smoke builds do not load the SDK.

The separate `--solo-pas-write-smoke` build is a test-only checkpoint tracer,
not an ordinary-play artifact. Its seeded Chromium fixture submits the native
pre-action saves through the SDK; writes are ordered and bounded, and the
display distinguishes pending, queued, synced and error. The Shell owns
revisions and durability. A timeout or disconnect after submission has an
unknown outcome and blocks further writes for that session; reloading does not
cancel the old host operation. The test harness holds the first captured bytes
until the second capture so its host latches stay within the SDK deadline.
The F6 test fixture also enables automatic fresh Stage 1 and synchronous
wave-1 victory checkpoints, without blocking gameplay on a receipt. This is
not release-ready: reload, terminal outcomes, Endless, late cores, other
choices, save-and-return, actual remote PAS and mobile remain UNVERIFIED.

The `--solo-pas-writable` build is an incomplete integration artifact. It
requires PAS read and write capabilities and sends whole-save wave checkpoints
asynchronously; gameplay does not wait for acknowledgement. Returning to the
menu reloads the last accepted checkpoint and replays the current wave.
Queued means local acceptance, not cloud synchronization. Reset Save Data is
disabled in this build until its asynchronous reset flow is implemented. Do
not deploy this artifact until terminal outcomes, later-wave choices and real
Shell persistence have been fully verified.

The writable smoke fixture tests campaign and Endless defeats with weakened
defenses and a campaign victory using a seeded final-wave number. The battle
simulation resolves each outcome; tests check terminal slots, settled rewards,
other slots and reload. These fixtures do not verify a naturally played full
campaign or actual Shell persistence.

This test-only artifact supplies empty, valid, invalid, missing and malformed
startup responses, including failed handoff and read, through an ephemeral filesystem handoff. Lua consumes the
handoff once using the native parser and normal startup consumer; acceptance
is signaled separately. The test verifies an interactive cross-origin menu and
loaded unlock and run slot, or a startup error without menu readiness. No saves
are written. Gating and ordering future writes and testing actual Shell
persistence remain future work.

In the test-only bundle, a seeded Stage 1 run captures the original full save
while wave 1 is in battle, verifies it selected the pre-battle checkpoint,
parses the native Lua text safely and restores that checkpoint after victory.
The comparison requires exact keys and discrete values; fractional numbers may
only differ by the original serializer's `tostring` precision. It reports the
first such field path and the count without printing values.

One early-game sample with one roster unit used 8,475 native bytes and 9,748
bytes in a representative JSON SDK envelope (55,788 bytes below 64 KiB);
timing and serialized values can change these numbers. This is not a bound for
later saves: more roster and inventory data, multiple campaign run slots, and
Endless tribes, reports and run slots can increase size.

The focused size matrix also runs with:

```sh
SLOTBOUND_WEB_SOLO_SMOKE=1 node --test --test-name-pattern='native checkpoint round trip|late checkpoint envelope sizes' tools/verify_web_menu.cjs
```

Its deterministic fixture dimensions are synthetic, not late-game play or a
worst-case bound. Starting with the real captured full save and roster unit,
each constructed `RunSave.make` slot has eight copies of that unit, three
level-2 items (IDs 01–03 from `src/game/item.lua`), a three-item shop, 80 spins
and 3,600 seconds. The full save includes the three `maxunit` upgrades
permitting eight units (`src/ui/upgrade.lua`) and clears of difficulties 1
and 2 on all stages, unlocking Stage 6, difficulty 3 and Endless
(`src/ui/mainmenu.lua`, `src/game/endless.lua`). Stage 6 is wave 25; the campaign case has all six stage
slots at wave 25. The combined case adds a separate Stage 6 Endless wave 61
slot, three valid depth tribe pairs, 60 synthetic report waves and inputs,
one best and one recent result, and seen tribe/gatekeeper data. Shapes follow
`collectRunState`, `run_save.lua`, `endless.lua` and `run_report.lua`; report
records are illustrative, not replay evidence. The test checks slot identity
and populated dimensions after the native parser and game normalization.
Captured baseline timing may change exact byte counts.

One run measured native / representative complete SDK envelope / signed
64 KiB margin: Stage 6 18,788 / 21,229 / +44,307 bytes; six campaigns
102,738 / 115,019 / -49,483; combined 125,682 / 140,785 / -75,249.
The over-cap cases block choosing raw storage. For comparison only, lossless
gzip + Base64 envelopes were 6,646 and 8,138 bytes respectively; the test
verifies decompression byte parity, not a production codec decision.
These local measurements are not Player Shell/PAS persistence evidence; the
ordinary browser preview still does not save progress.

The standalone `tools/web_pas_codec.mjs` encodes unchanged native bytes as
`{ codec: "gzip-base64-v1", payload }` using browser gzip streams and padded
Base64. It is not included in the ordinary preview or wired to persistence.
Both directions enforce the native 48 MiB limit; decode also limits encoded
input to 64 KiB and cancels inflation on overflow. Encoded field size is not
the complete SDK envelope: the SDK remains authoritative on writes. Errors
use stable `CHECKPOINT_` codes for invalid bytes, shape, Base64 or gzip,
unsupported codec or streams, and encoded or native size limits.

Run the browser codec and fixture checks with:

```sh
SLOTBOUND_WEB_SOLO_SMOKE=1 node --test --test-name-pattern='late checkpoint envelope sizes|browser checkpoint codec' tools/verify_web_menu.cjs
```

Chromium exercises all three synthetic fixtures and measures complete
representative envelopes with actual codec fields. These repetitive fixtures
do not establish a worst-case bound. Real iPhone Safari and Android Chrome
compatibility, actual late-game play and Shell/PAS persistence remain unverified.

The standalone `tools/web_pas_storage.mjs` tracer binds to an already
connected RuntimeClient-compatible storage port. `createCheckpointStorage(port)`
provides `load(restore)`, `save(bytes, summary)`, and `flush()`. Load reads
the `auto` slot once per attempt; a nonempty schema 1 save is decoded and
the async native restore callback must succeed (reject or return `false` to
refuse it). Writes and flushes are blocked until load succeeds. Failed loads
may be retried; concurrent loads and reload after success are rejected.
Save forwards the SDK result and errors without inventing revisions or retries.

Run the fake-port unit tests with `node --test tools/test_web_pas_storage.mjs`.
This is not loaded by previews and is not SDK, iframe, or Shell integration
evidence; actual persistence and mobile browser compatibility remain unverified.

## 仓库目录结构

```text
project/                    游戏源码与全量资源（Lua、贴图、音频、字体、13 国语言 JSON）
  conf.lua / main.lua       窗口配置与主循环入口
  .luarc.json               LuaLS 语言服务配置
  native/slotbound_luck.dll 预编译原生概率与保底动态库
  src/dev_config.lua        本地开发开关（去完整性锁定、隔离存档、离线模式、中文路径适配）
  src/dev_tools.lua         可选 F1~F5 调试工具栏
native/slotbound_luck.c     原生概率与保底 C 源码
runtime/love-11.5-win64/    LÖVE 11.5 Windows x64 + ANGLE 运行库及开源许可证
tools/                      原生编译、独立打包与自动化回归验证脚本
analysis/                   480 模块索引与只读 JSON 数值速查表
run.ps1 / verify.ps1        一键启动与一键回归验收脚本
```

## 文档导读

- **工程交接总文档（交付范围、验收基线、开发开关与后续改造备忘）**：[交接文档.md](交接文档.md)
- **改数值 / 加技能 / 加敌人 / 加特效 / 打包发版实战地图**：[二次开发指南.md](二次开发指南.md)
- **工程结构与模块说明**：[工程还原说明.md](工程还原说明.md)
- **底层构造、拆包清单与性能基线**：[游戏构造分析.md](游戏构造分析.md)
- **480 个源码模块完整索引**：[analysis/模块索引.md](analysis/模块索引.md)

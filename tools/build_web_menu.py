"""Build Slotbound browser previews from the pinned love.js runtime."""

import argparse
import base64
import hashlib
import io
import json
import os
from pathlib import Path, PurePosixPath
import re
import subprocess
import tarfile
from tempfile import TemporaryDirectory
from urllib.request import urlopen
from zipfile import ZIP_DEFLATED, ZipFile

from web_lua_keys import normalize_table_keys

ROOT = Path(__file__).resolve().parents[1]
RUNTIME_VERSION = "11.4.1"
RUNTIME_ARCHIVE = f"love.js-{RUNTIME_VERSION}.tgz"
RUNTIME_URL = f"https://registry.npmjs.org/love.js/-/{RUNTIME_ARCHIVE}"
RUNTIME_SHA512 = (
    "NLMD2GpIHOCsflgulr18p4+Crizfixgo5ZMbJmDrqVuR7jdketbUDL7X+"
    "LCR2o2uMkVU8ZwXnRwT86S7A75yhA=="
)
SDK_NAME = "@randseed/game-sdk"
SDK_INSTALL = f"node_modules/{SDK_NAME}"
DIST = ROOT / "dist" / "web-menu"
SOLO_TITLE = "Slotbound - Solo Preview"
RANDSEED_PAGE_MARKER = b'<meta name="slotbound-build" content="randseed">'
STAGES = [f"src/audio/soundtrack/stage{i}.mp3" for i in range(1, 7)]
BROWSER_FILES = ("love.js", "love.wasm", "theme/love.css", "theme/bg.png")
LEGACY_RANDSEED_LOADER_FILES = ("loading-logo.png", "loading-background.png", "randseed_loading.css",
                               "randseed_runtime.js", "randseed_progress.js")
RANDSEED_FILES = frozenset((*BROWSER_FILES, "LOVEJS-LICENSE.txt", "icon.png",
                           "index.html", "game.js", "game.data", "web_stage_music.js", *LEGACY_RANDSEED_LOADER_FILES))
STAGE_ASSET = re.compile(r"stage-music/stage[1-6]-[a-f0-9]{64}\.mp3")


def pack_runtime_with_npm(node, npm):
    with TemporaryDirectory(prefix="slotbound-runtime-") as directory:
        subprocess.run([
            node, npm, "pack", f"love.js@{RUNTIME_VERSION}", "--ignore-scripts",
            "--prefer-offline", "--loglevel=warn", "--pack-destination", directory,
        ], check=True, cwd=ROOT)
        return (Path(directory) / RUNTIME_ARCHIVE).read_bytes()


def read_runtime(tarball):
    node = os.environ.get("npm_node_execpath")
    npm = os.environ.get("npm_execpath")
    if tarball:
        package = tarball.read_bytes()
    elif node and npm:
        package = pack_runtime_with_npm(node, npm)
    else:
        with urlopen(RUNTIME_URL, timeout=30) as response:
            package = response.read()
    if base64.b64encode(hashlib.sha512(package).digest()).decode() != RUNTIME_SHA512:
        raise ValueError(f"love.js {RUNTIME_VERSION} package integrity check failed")
    return package


def sdk_archive_files(tarball, lock):
    package = tarball.read_bytes()
    digest = base64.b64encode(hashlib.sha512(package).digest()).decode()
    if lock["integrity"] != f"sha512-{digest}":
        raise ValueError(f"game-sdk {lock['version']} package integrity check failed")
    files = {}
    with tarfile.open(fileobj=io.BytesIO(package), mode="r:gz") as archive:
        for member in archive:
            path = PurePosixPath(member.name)
            if (path.as_posix() != member.name or path.parts[:1] != ("package",)
                    or ".." in path.parts or "\\" in member.name or ":" in member.name
                    or not (member.isfile() or member.isdir())):
                raise ValueError(f"Unexpected game-sdk archive entry: {member.name}")
            if member.isfile():
                relative = path.relative_to("package")
                if relative.as_posix() in {"LICENSE", "package.json"} or (
                        relative.parts[:1] == ("dist",) and relative.suffix == ".js"):
                    if relative in files:
                        raise ValueError(f"Duplicate game-sdk archive entry: {member.name}")
                    files[relative] = archive.extractfile(member).read()
    return files


def sdk_installed_files(package):
    if not (package / "package.json").is_file():
        raise ValueError("Run npm ci before building with the game SDK.")
    dist = package / "dist"
    files = {}
    for path in (package, dist, package / "package.json", package / "LICENSE", *dist.rglob("*")):
        if path.is_symlink():
            raise ValueError(f"Unexpected game-sdk symlink: {path.relative_to(package)}")
        if path.is_file() and (path.parent == package or path.suffix == ".js"):
            files[PurePosixPath(path.relative_to(package).as_posix())] = path.read_bytes()
    return files


def read_sdk(tarball):
    lock = json.loads((ROOT / "package-lock.json").read_text(encoding="utf-8"))["packages"][SDK_INSTALL]
    files = sdk_archive_files(tarball, lock) if tarball else sdk_installed_files(ROOT / SDK_INSTALL)
    manifest = json.loads(files.pop(PurePosixPath("package.json"), b"{}"))
    if manifest.get("name") != SDK_NAME or manifest.get("version") != lock["version"]:
        raise ValueError(f"Expected npm {SDK_NAME}@{lock['version']}. Run npm ci before building.")
    if not {PurePosixPath("dist/index.js"), PurePosixPath("LICENSE")}.issubset(files):
        raise ValueError("Missing game-sdk browser entry point or license")
    return {path.relative_to("dist") if path.parts[0] == "dist" else path: data
            for path, data in files.items()}


WEB_HOME_MENU = "src/ui/mainmenu.lua"
WEB_HOME_MENU_CHANGES = {
    'quit entry': (
        ',\n\t{\n\t\tid = "exit",\n\t\ttextKey = "menu_exit"\n\t}\n}',
        '\n}',
    ),
    'row layout': (
        'local v24 = math.floor(v9 + (i - 1) * gap + v13 / 2 + menuButtonsOffsetY)',
        'local v24 = math.floor(v9 + (i - 0.5) * gap + v13 / 2 + menuButtonsOffsetY)',
    ),
}


def adapt_web_home_menu(source):
    newline = "\r\n" if "\r\n" in source else "\n"
    for label, (marker, replacement) in WEB_HOME_MENU_CHANGES.items():
        marker = marker.replace("\n", newline)
        if source.count(marker) != 1:
            raise ValueError(f"Expected one web home menu {label} in {WEB_HOME_MENU}")
        source = source.replace(marker, replacement.replace("\n", newline), 1)
    return source


def read_game_lua(path, relative, *, include_smoke, randseed):
    source = path.read_bytes().decode("utf-8")
    name = relative.as_posix()
    if name == WEB_HOME_MENU:
        # Remove the native Quit button from both rendering and input in browser archives.
        source = adapt_web_home_menu(source)
    if name == "main.lua":
        if include_smoke:
            source += '\nassert(love.filesystem.load("web-solo-smoke.lua"))()\n'
        if randseed:
            source += '\nrequire("src.randseed_audio")\n'
    return normalize_table_keys(source, relative)


def build_game(solo, smoke, startup_smoke=False, startup_runtime=False, write_smoke=False, writable=False, writable_smoke=False, *, randseed=False):
    project = ROOT / "project"
    archive = io.BytesIO()
    with ZipFile(archive, "w", ZIP_DEFLATED, compresslevel=1) as game:
        for path in sorted(project.rglob("*")):
            relative = path.relative_to(project)
            if path.is_symlink():
                raise ValueError(f"Unexpected symlink in game source: {relative}")
            if any(part.startswith(".") or part == "native" for part in relative.parts):
                continue
            if solo and relative.as_posix() in STAGES:
                continue
            if (not path.is_file() or path.name in {"web-menu.flag", "web-solo.flag", "web-randseed.flag"}
                    or path.suffix in {".dll", ".exe", ".log"}):
                continue
            if path.suffix == ".lua":
                text = read_game_lua(path, relative, include_smoke=smoke or startup_runtime, randseed=randseed)
                game.writestr(relative.as_posix(), text)
            else:
                game.write(path, relative.as_posix())
        game.writestr("web-solo.flag" if solo else "web-menu.flag", "browser-preview\n")
        if randseed:
            game.writestr("web-randseed.flag", "randseed-release\n")
            audio_bridge = (ROOT / "tools" / "randseed_audio.lua").read_bytes()
            game.writestr("src/randseed_audio.lua", audio_bridge)
        if smoke or startup_runtime:
            game.write(ROOT / "tools" / "verify_web_solo.lua", "web-solo-smoke.lua")
        if startup_smoke:
            game.writestr("web-pas-startup-smoke.flag", "test-only\n")
        if startup_runtime:
            game.writestr("web-pas-runtime.flag", "read-only\n")
        if write_smoke:
            game.writestr("web-pas-write-smoke.flag", "test-only\n")
        if writable:
            game.writestr("web-pas-writable.flag", "integration-in-progress\n")
        if writable_smoke:
            game.writestr("web-pas-writable-smoke.flag", "test-only\n")
    return archive.getvalue()


def runtime_file(runtime, name):
    with runtime.extractfile(f"package/{name}") as content:
        return content.read()


def render(template, values):
    for marker, value in values.items():
        if marker not in template:
            raise ValueError(f"Missing love.js template marker: {marker}")
        template = template.replace(marker, value)
    return template


def randseed_output():
    output = DIST.parent
    error = "RandSeed requires a clean or previously built dist directory. Move other build outputs aside."
    if output.is_symlink() or (output.exists() and not output.is_dir()):
        raise SystemExit(error)
    has_output = False
    for path in output.rglob("*"):
        has_output = True
        relative = path.relative_to(output).as_posix()
        if path.is_symlink():
            raise SystemExit(f"{error} Unexpected path: dist/{relative}")
        if path.is_dir() and relative in {"theme", "stage-music"}:
            continue
        if path.is_file() and (relative in RANDSEED_FILES or STAGE_ASSET.fullmatch(relative)):
            continue
        raise SystemExit(f"{error} Unexpected path: dist/{relative}")
    if has_output:
        index = output / "index.html"
        if not index.is_file():
            raise SystemExit(error)
        with index.open("rb") as html:
            header = html.read(4096)
            if RANDSEED_PAGE_MARKER not in header and f"<title>{SOLO_TITLE}</title>".encode() not in header:
                raise SystemExit(error)
    return output


def observe_randseed_package(loader):
    # The pinned packager owns the single request and its IndexedDB cache.
    hooks = {
        "function fetchRemotePackage(packageName, packageSize, callback, errback) {":
            "Module.slotboundProgress.selectPackage(false);",
        "function fetchCachedPackage(db, packageName, callback, errback) {":
            "Module.slotboundProgress.selectPackage(true);",
        "xhr.onprogress = function(event) {":
            "Module.slotboundProgress.archiveProgress(xhr, event);",
        "var packageData = xhr.response;":
            "if (!Module.slotboundProgress.archiveReceived(packageData?.byteLength)) return;",
    }
    for marker, observation in hooks.items():
        if loader.count(marker) != 1:
            raise ValueError(f"Expected one love.js package hook: {marker}")
        loader = loader.replace(marker, f"{marker}\n      {observation}", 1)
    return loader


def render_game_loader(runtime, game, *, randseed=False):
    metadata = {
        "package_uuid": hashlib.sha256(game).hexdigest(),
        "remote_package_size": len(game),
        "files": [
            {"filename": "/game.love", "start": 0, "end": len(game), "audio": False}
        ],
    }
    loader = render(runtime_file(runtime, "src/game.js").decode(), {
        "{{{create_file_paths}}}": "",
        "{{{metadata}}}": json.dumps(metadata),
    })
    return observe_randseed_package(loader) if randseed else loader


def write_browser_files(output, runtime, game, html, *, randseed=False):
    loader = render_game_loader(runtime, game, randseed=randseed)
    output.mkdir(parents=True, exist_ok=True)
    (output / "theme").mkdir(exist_ok=True)
    for name in BROWSER_FILES:
        (output / name).write_bytes(runtime_file(runtime, f"src/compat/{name}"))
    (output / "LOVEJS-LICENSE.txt").write_bytes(runtime_file(runtime, "LICENSE"))
    (output / "icon.png").write_bytes((ROOT / "project" / "icon.png").read_bytes())
    (output / "index.html").write_text(html, encoding="utf-8")
    (output / "game.js").write_text(loader, encoding="utf-8")
    (output / "game.data").write_bytes(game)


def report_build(output, game):
    total = sum(path.stat().st_size for path in output.rglob("*") if path.is_file())
    print(f"Built {output}: startup game data {len(game):,} bytes; published total {total:,} bytes")


def inline_loader_source(name, element):
    body = (ROOT / "tools" / name).read_text(encoding="utf-8")
    if re.search(rf"</{element}(?:[\s/>]|$)", body, re.IGNORECASE):
        raise ValueError(f"Unexpected HTML closing tag in {name}")
    return body


def loading_image_data(name):
    asset = ROOT / "project/src/sprites/mainmenu" / name
    return "data:image/png;base64," + base64.b64encode(asset.read_bytes()).decode("ascii")


def build_randseed(package, game, output):
    template = (ROOT / "tools" / "randseed_index.html").read_text(encoding="utf-8")
    style = render(inline_loader_source("randseed_loading.css", "style"), {
        "{{loading_background}}": loading_image_data("mainbackground/main.png"),
    })
    html = render(template, {
        "{{game_data_bytes}}": str(len(game)),
        "{{loading_style}}": style,
        "{{loading_logo}}": loading_image_data("logo.png"),
        "{{runtime_bridge}}": inline_loader_source("randseed_runtime.js", "script"),
        "{{loading_progress}}": inline_loader_source("randseed_progress.js", "script"),
    })
    with tarfile.open(fileobj=io.BytesIO(package), mode="r:gz") as runtime:
        write_browser_files(output, runtime, game, html, randseed=True)
    emit_stage_music(output)
    for name in LEGACY_RANDSEED_LOADER_FILES:
        (output / name).unlink(missing_ok=True)
    report_build(output, game)


def build_preview(package, game, solo, smoke, startup_smoke=False, sdk=None, write_smoke=False, writable=False, writable_smoke=False):
    output = DIST.with_name("web-solo-pas-writable-smoke" if writable_smoke else "web-solo-pas-writable" if writable else "web-solo-pas-write-smoke" if write_smoke else "web-solo-pas-runtime" if sdk else "web-solo-pas-startup-smoke" if startup_smoke else
                            "web-solo-smoke" if smoke else "web-solo") if solo else DIST
    title = SOLO_TITLE if solo else "Slotbound - Menu Preview"
    notice = "Local solo preview. Saves are disabled." if solo else "Menu preview only. Gameplay is disabled."
    if write_smoke:
        title = "Slotbound - PAS Write Test"
        notice = "Test-only checkpoint writes. Not for ordinary play."
    if writable:
        title = "Slotbound - PAS Integration"
        notice = "PAS integration in progress. Gameplay saves are not yet enabled."
    with tarfile.open(fileobj=io.BytesIO(package), mode="r:gz") as runtime:
        html = render(runtime_file(runtime, "src/compat/index.html").decode(), {
            "<h1>{{title}}</h1>": f"<h1>{{{{title}}}}</h1>\n        <p>{notice}</p>",
            "{{title}}": title,
            "{{{arguments}}}": '["./game.love"]',
            "{{memory}}": "536870912",
            "window.onload = function () { window.focus(); };": "",
            "</head>": '<link rel="icon" href="icon.png">\n  </head>',
        })
        if solo:
            html = html.replace('<script type="text/javascript" src="game.js"></script>',
                '<script src="web_stage_music.js"></script>\n    <script type="text/javascript" src="game.js"></script>')
        if startup_smoke:
            html = html.replace('<script src="web_stage_music.js"></script>',
                '<script src="web_stage_music.js"></script>\n    <script src="web_pas_startup_smoke.js"></script>')
        if sdk:
            html = render(html, {
                '<script type="text/javascript" src="game.js"></script>':
                    '<script type="module" src="web_pas_runtime_startup.mjs"></script>',
                '<script async type="text/javascript" src="love.js" onload="applicationLoad(this)"></script>': "",
            })
        if write_smoke:
            html = html.replace('<script type="module" src="web_pas_runtime_startup.mjs"></script>',
                '<script>window.slotboundPasWriteSmoke = true;</script>\n'
                '    <script type="module" src="web_pas_runtime_startup.mjs"></script>')
        if writable:
            html = html.replace('<script type="module" src="web_pas_runtime_startup.mjs"></script>',
                '<script>window.slotboundPasWritable = true;</script>\n'
                '    <script type="module" src="web_pas_runtime_startup.mjs"></script>')
        write_browser_files(output, runtime, game, html)
        if solo:
            emit_stage_music(output)
        if startup_smoke:
            (output / "web_pas_startup_smoke.js").write_text(STARTUP_SMOKE_JS, encoding="utf-8")
        if sdk:
            emit_sdk(output, sdk)
            for name in ("web_pas_runtime_startup.mjs", "web_pas_storage.mjs", "web_pas_codec.mjs"):
                (output / name).write_bytes((ROOT / "tools" / name).read_bytes())
    report_build(output, game)


def emit_sdk(output, files):
    sdk_dir = output / "sdk"
    for relative, data in files.items():
        path = sdk_dir / relative
        if sdk_dir.is_symlink() or any((sdk_dir / part).is_symlink() for part in (relative, *relative.parents)):
            raise ValueError(f"Unexpected game-sdk output symlink: {path.relative_to(output)}")
        path.parent.mkdir(exist_ok=True, parents=True)
        path.write_bytes(data)


def emit_stage_music(output):
    assets = output / "stage-music"
    assets.mkdir(exist_ok=True)
    for old in assets.glob("stage*-*.mp3"):
        old.unlink()
    names = []
    for index, path in enumerate(STAGES, 1):
        audio = (ROOT / "project" / path).read_bytes()
        name = f"stage-music/stage{index}-{hashlib.sha256(audio).hexdigest()}.mp3"
        (output / name).write_bytes(audio)
        names.append(name)
    script = (ROOT / "tools/web_stage_music.js").read_text(encoding="utf-8")
    (output / "web_stage_music.js").write_text(script.replace("__STAGE_ASSETS__", json.dumps(names)), encoding="utf-8")


# The harness installs a prepared result before love.js starts. This bridge
# only transports it into the ephemeral LÖVE mount on the synchronous request.
STARTUP_SMOKE_JS = """
(() => {
  const input = window.slotboundStartupSmoke;
  const prepared = input && {
    status: input.status,
    dataDirectory: input.dataDirectory === true,
    failRead: input.failRead === true,
    failHandoff: input.failHandoff === true,
    bytes: input.bytes === undefined ? undefined : new Uint8Array(input.bytes)
  };
  const previous = Module.print || console.log.bind(console);
  Module.print = (message) => {
    previous(message);
    const request = /^SLOTBOUND_PAS_STARTUP_REQUEST (.+)$/.exec(message);
    if (request && prepared) {
      try {
        if (prepared.bytes !== undefined)
          Module.FS_createDataFile(request[1], "data",
            prepared.bytes, true, true);
        if (prepared.dataDirectory)
          Module.FS_createPath(request[1], "data", true, true);
        if (prepared.failRead)
          Module.FS_createDataFile(request[1], "fail-read", new Uint8Array(), true, true);
        if (prepared.failHandoff) throw new Error("test handoff failure");
        if (typeof prepared.status === "string")
          Module.FS_createDataFile(request[1], "status",
            new TextEncoder().encode(prepared.status), true, true);
      } catch (_) { console.log("SLOTBOUND_PAS_STARTUP_HANDOFF_FAILED"); }
    }
    if (/^SLOTBOUND_PAS_STARTUP_ACCEPTED (empty|present)$/.test(message))
      window.slotboundStartupAccepted = true;
  };
})();
"""


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--runtime-tarball", type=Path, help="Use a local love.js 11.4.1 npm tarball")
    parser.add_argument("--sdk-tarball", type=Path, help="Use a local npm tarball matching the locked game SDK")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--solo", action="store_true", help="Allow local gameplay")
    mode.add_argument("--randseed", action="store_true", help="Export the local solo game to dist for RandSeed")
    mode.add_argument("--solo-smoke", action="store_true", help="Build a test-only playthrough")
    mode.add_argument("--solo-pas-startup-smoke", action="store_true", help="Build test-only native startup tracer")
    mode.add_argument("--solo-pas-runtime", action="store_true", help="Build read-only PAS startup artifact")
    mode.add_argument("--solo-pas-write-smoke", action="store_true", help="Build test-only PAS write tracer")
    mode.add_argument("--solo-pas-writable", action="store_true", help="Build incomplete writable PAS integration")
    mode.add_argument("--solo-pas-writable-smoke", action="store_true", help="Build test-only writable PAS gameplay tracer")
    args = parser.parse_args()
    if args.randseed:
        output = randseed_output()
        build_randseed(read_runtime(args.runtime_tarball), build_game(solo=True, smoke=False, randseed=True), output)
        raise SystemExit(0)
    writable = args.solo_pas_writable or args.solo_pas_writable_smoke
    solo = args.solo or args.solo_smoke or args.solo_pas_startup_smoke or args.solo_pas_runtime or args.solo_pas_write_smoke or writable
    smoke = args.solo_smoke or args.solo_pas_startup_smoke
    runtime = args.solo_pas_runtime or args.solo_pas_write_smoke or writable
    sdk = read_sdk(args.sdk_tarball) if runtime else None
    build_preview(read_runtime(args.runtime_tarball), build_game(solo, smoke, args.solo_pas_startup_smoke, runtime, args.solo_pas_write_smoke, writable, args.solo_pas_writable_smoke),
                  solo, smoke, args.solo_pas_startup_smoke, sdk, args.solo_pas_write_smoke, writable, args.solo_pas_writable_smoke)

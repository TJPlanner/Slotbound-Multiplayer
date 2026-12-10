"""Build the Slotbound menu-only browser preview from the pinned love.js runtime."""

import argparse
import base64
import hashlib
import io
import json
from pathlib import Path
import tarfile
from urllib.request import urlopen
from zipfile import ZIP_DEFLATED, ZipFile

from web_lua_keys import normalize_table_keys

ROOT = Path(__file__).resolve().parents[1]
RUNTIME_URL = "https://registry.npmjs.org/love.js/-/love.js-11.4.1.tgz"
RUNTIME_SHA512 = (
    "NLMD2GpIHOCsflgulr18p4+Crizfixgo5ZMbJmDrqVuR7jdketbUDL7X+"
    "LCR2o2uMkVU8ZwXnRwT86S7A75yhA=="
)
DIST = ROOT / "dist" / "web-menu"


def read_runtime(tarball):
    if tarball:
        package = tarball.read_bytes()
    else:
        with urlopen(RUNTIME_URL, timeout=30) as response:
            package = response.read()
    if base64.b64encode(hashlib.sha512(package).digest()).decode() != RUNTIME_SHA512:
        raise ValueError("love.js 11.4.1 package integrity check failed")
    return package


def build_game():
    project = ROOT / "project"
    archive = io.BytesIO()
    with ZipFile(archive, "w", ZIP_DEFLATED, compresslevel=1) as game:
        for path in sorted(project.rglob("*")):
            relative = path.relative_to(project)
            if path.is_symlink():
                raise ValueError(f"Unexpected symlink in game source: {relative}")
            if any(part.startswith(".") or part == "native" for part in relative.parts):
                continue
            if path.is_file() and path.name != "web-menu.flag" and path.suffix not in {".dll", ".exe", ".log"}:
                if path.suffix == ".lua":
                    text = path.read_bytes().decode("utf-8")
                    game.writestr(relative.as_posix(), normalize_table_keys(text, relative))
                else:
                    game.write(path, relative.as_posix())
        game.writestr("web-menu.flag", "menu-only\n")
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


def build_preview(package, game):
    metadata = {
        "package_uuid": hashlib.sha256(game).hexdigest(),
        "remote_package_size": len(game),
        "files": [
            {"filename": "/game.love", "start": 0, "end": len(game), "audio": False}
        ],
    }
    with tarfile.open(fileobj=io.BytesIO(package), mode="r:gz") as runtime:
        html = render(runtime_file(runtime, "src/compat/index.html").decode(), {
            "<h1>{{title}}</h1>": "<h1>{{title}}</h1>\n        <p>Menu preview only. Gameplay is disabled.</p>",
            "{{title}}": "Slotbound - Menu Preview",
            "{{{arguments}}}": '["./game.love"]',
            "{{memory}}": "536870912",
            "window.onload = function () { window.focus(); };": "",
            "</head>": '<link rel="icon" href="icon.png">\n  </head>',
        })
        loader = render(runtime_file(runtime, "src/game.js").decode(), {
            "{{{create_file_paths}}}": "",
            "{{{metadata}}}": json.dumps(metadata),
        })
        DIST.mkdir(parents=True, exist_ok=True)
        (DIST / "theme").mkdir(exist_ok=True)
        for name in ("love.js", "love.wasm", "theme/love.css", "theme/bg.png"):
            (DIST / name).write_bytes(runtime_file(runtime, f"src/compat/{name}"))
        (DIST / "LOVEJS-LICENSE.txt").write_bytes(runtime_file(runtime, "LICENSE"))
        (DIST / "icon.png").write_bytes((ROOT / "project" / "icon.png").read_bytes())
        (DIST / "index.html").write_text(html, encoding="utf-8")
        (DIST / "game.js").write_text(loader, encoding="utf-8")
        (DIST / "game.data").write_bytes(game)
    print(f"Built {DIST} ({len(game):,} bytes of game data)")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--runtime-tarball", type=Path, help="Use a local love.js 11.4.1 npm tarball")
    args = parser.parse_args()
    build_preview(read_runtime(args.runtime_tarball), build_game())

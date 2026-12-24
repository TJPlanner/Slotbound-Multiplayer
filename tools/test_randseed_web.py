"""Verify the artifact produced by npm run build."""

from base64 import b64decode, b64encode
from hashlib import sha256, sha512
from io import BytesIO
import json
from pathlib import Path, PurePosixPath
import re
from tarfile import TarInfo, open as open_tar
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch
from zipfile import ZipFile

import build_web_menu


class RandSeedWebTests(unittest.TestCase):
    def test_dist_contains_the_playable_solo_export(self):
        root = build_web_menu.ROOT
        dist = root / "dist"
        html = (dist / "index.html").read_text(encoding="utf-8")
        self.assertRegex(html, r"<head\b[^>]*>")
        self.assertIn("<title>Slotbound</title>", html)
        self.assertIn(build_web_menu.RANDSEED_PAGE_MARKER.decode(), html)
        self.assertIn('<canvas id="canvas" width="1280" height="720"', html)
        self.assertIn('role="status"', html)
        self.assertIn('<progress id="archive-progress" aria-label="Startup activity"></progress>', html)
        self.assertIn('<ol id="loading-steps" class="loading-steps" aria-label="Startup stages">', html)
        self.assertIn('<li id="connected-step" data-complete hidden>Connected</li>', html)
        self.assertNotRegex(html, r'<script\b[^>]*\bsrc=|<link\b[^>]*\brel="stylesheet"|\{\{[a-z_]+\}\}')
        self.assertIn((root / "tools/randseed_runtime.js").read_text(encoding="utf-8"), html)
        self.assertIn((root / "tools/randseed_progress.js").read_text(encoding="utf-8"), html)
        self.assertIn(f"const archiveSize = {(dist / 'game.data').stat().st_size};", html)
        self.assertIn("addEventListener('load', () => startGame()", html)
        self.assertNotRegex(html, r"<h1\b|<footer\b|Go Fullscreen|Powered By|Built with|loadingCanvas")
        expected = {
            "index.html", "icon.png", "game.js", "game.data", "love.js", "love.wasm",
            "theme/love.css", "theme/bg.png", "web_stage_music.js", "LOVEJS-LICENSE.txt",
        }
        images = re.findall(r'data:image/png;base64,([A-Za-z0-9+/=]+)', html)
        self.assertEqual([b64decode(image, validate=True) for image in images], [
            (root / "project/src/sprites/mainmenu" / name).read_bytes()
            for name in ("mainbackground/main.png", "logo.png")
        ])
        music = []
        for index, name in enumerate(build_web_menu.STAGES, 1):
            original = (root / "project" / name).read_bytes()
            relative = f"stage-music/stage{index}-{sha256(original).hexdigest()}.mp3"
            self.assertEqual((dist / relative).read_bytes(), original)
            expected.add(relative)
            music.append(relative)
        actual = {path.relative_to(dist).as_posix() for path in dist.rglob("*") if path.is_file()}
        self.assertEqual(actual, expected)
        stage_bridge = (dist / "web_stage_music.js").read_text(encoding="utf-8")
        self.assertIn(json.dumps(music), stage_bridge)
        loader = (dist / "game.js").read_text(encoding="utf-8")
        for hook in ("selectPackage(false)", "selectPackage(true)", "archiveProgress(xhr, event)",
                     "archiveReceived(packageData?.byteLength)"):
            self.assertEqual(loader.count(f"Module.slotboundProgress.{hook}"), 1)
        with (dist / "love.wasm").open("rb") as wasm:
            self.assertEqual(wasm.read(4), b"\0asm")
        with ZipFile(dist / "game.data") as archive:
            names = set(archive.namelist())
            self.assertIn("main.lua", names)
            self.assertTrue(archive.read("main.lua").rstrip().endswith(b'require("src.randseed_audio")'))
            self.assertEqual(archive.read("src/randseed_audio.lua"), (root / "tools/randseed_audio.lua").read_bytes())
            self.assertIn("src/audio/soundtrack/mainmenu.ogg", names)
            self.assertIn("web-solo.flag", names)
            self.assertEqual(archive.read("web-randseed.flag"), b"randseed-release\n")
            self.assertNotIn("web-menu.flag", names)
            self.assertFalse(names.intersection(build_web_menu.STAGES))
            self.assertFalse(any(re.search(r"(^native/|\.(exe|dll)$|^web-(pas-|solo-smoke))", name) for name in names))

    def test_release_home_menu_contains_only_play_and_settings(self):
        name = build_web_menu.WEB_HOME_MENU
        project = build_web_menu.ROOT / "project"
        desktop = (project / name).read_text(encoding="utf-8")
        desktop_buttons = desktop.split("M.buttons = {", 1)[1].split("\n}", 1)[0]
        self.assertEqual(re.findall(r'id = "([^"]+)"', desktop_buttons), ["play", "settings", "exit"])

        with ZipFile(build_web_menu.ROOT / "dist/game.data") as archive:
            web = archive.read(name).decode("utf-8")
        web_buttons = web.split("M.buttons = {", 1)[1].split("\n}", 1)[0]
        self.assertEqual(re.findall(r'id = "([^"]+)"', web_buttons), ["play", "settings"])
        self.assertIn("v9 + (i - 0.5) * gap + v13 / 2 + menuButtonsOffsetY", web)

    def test_home_menu_adaptation_is_scoped_to_the_browser_archive_entry(self):
        name = build_web_menu.WEB_HOME_MENU
        source = (build_web_menu.ROOT / "project" / name).read_bytes()
        with TemporaryDirectory() as directory:
            root = Path(directory)
            home = root / "project" / name
            home.parent.mkdir(parents=True)
            home.write_bytes(source.replace(b"\r\n", b"\n").replace(b"\n", b"\r\n"))
            other = home.with_name("other.lua")
            other.write_bytes(home.read_bytes())
            with patch.object(build_web_menu, "ROOT", root):
                package = build_web_menu.build_game(solo=False, smoke=False)
            with ZipFile(BytesIO(package)) as archive:
                expected_other = build_web_menu.normalize_table_keys(other.read_bytes().decode("utf-8"), Path("src/ui/other.lua"))
                self.assertEqual(archive.read("src/ui/other.lua").decode("utf-8"), expected_other)
                self.assertIn(b'textKey = "menu_settings"\r\n\t}\r\n}', archive.read(name))
                self.assertNotIn(b'textKey = "menu_exit"', archive.read(name))
            self.assertEqual(home.read_bytes(), other.read_bytes())

    def test_home_menu_adaptation_rejects_missing_and_duplicate_anchors(self):
        name = build_web_menu.WEB_HOME_MENU
        source = (build_web_menu.ROOT / "project" / name).read_text(encoding="utf-8")
        for label, (marker, _) in build_web_menu.WEB_HOME_MENU_CHANGES.items():
            for replacement in ("", marker + marker):
                with self.subTest(label=label, duplicate=bool(replacement)):
                    drift = source.replace(marker, replacement, 1)
                    self.assertRaisesRegex(
                        ValueError, f"Expected one web home menu {label}", build_web_menu.adapt_web_home_menu, drift,
                    )

    def test_other_builds_are_left_intact(self):
        for name in ("Slotbound.exe", "web-solo/index.html", "index.html"):
            with self.subTest(name=name), TemporaryDirectory() as directory:
                output = Path(directory) / "dist"
                output.mkdir()
                with patch.object(build_web_menu, "DIST", output / "web-menu"):
                    self.assertEqual(build_web_menu.randseed_output(), output)
                    path = output / name
                    path.parent.mkdir(exist_ok=True)
                    path.write_bytes(b"keep")
                    with self.assertRaisesRegex(SystemExit, "Move other build outputs aside"):
                        build_web_menu.randseed_output()
                    self.assertEqual(path.read_bytes(), b"keep")

    def test_package_hook_fails_on_template_drift(self):
        with self.assertRaisesRegex(ValueError, "Expected one love.js package hook"):
            build_web_menu.observe_randseed_package("unrecognized package loader")

    def test_nonrelease_archives_do_not_inherit_randseed_flag(self):
        from io import BytesIO
        with TemporaryDirectory() as directory:
            root = Path(directory)
            project = root / "project"
            project.mkdir()
            (project / "web-randseed.flag").write_text("stray flag", encoding="utf-8")
            for solo in (True, False):
                with self.subTest(solo=solo), patch.object(build_web_menu, "ROOT", root):
                    with ZipFile(BytesIO(build_web_menu.build_game(solo, smoke=False))) as archive:
                        self.assertEqual(archive.namelist(), ["web-solo.flag" if solo else "web-menu.flag"])

    def test_symlink_is_never_reused(self):
        with TemporaryDirectory() as directory:
            root = Path(directory)
            output = root / "dist"
            output.mkdir()
            original = root / "outside.html"
            original.write_bytes(b"keep")
            (output / "index.html").symlink_to(original)
            with patch.object(build_web_menu, "DIST", output / "web-menu"):
                with self.assertRaisesRegex(SystemExit, "Unexpected path"):
                    build_web_menu.randseed_output()
            self.assertEqual(original.read_bytes(), b"keep")

    def test_previous_and_current_randseed_outputs_can_be_rebuilt(self):
        for header in (f"<title>{build_web_menu.SOLO_TITLE}</title>".encode(),
                       build_web_menu.RANDSEED_PAGE_MARKER):
            with self.subTest(header=header), TemporaryDirectory() as directory:
                output = Path(directory) / "dist"
                output.mkdir()
                (output / "index.html").write_bytes(header)
                with patch.object(build_web_menu, "DIST", output / "web-menu"):
                    self.assertEqual(build_web_menu.randseed_output(), output)


    def test_pas_sdk_preserves_nested_npm_modules_and_license(self):
        sdk = build_web_menu.read_sdk(None)
        installed = build_web_menu.ROOT / build_web_menu.SDK_INSTALL
        with TemporaryDirectory() as directory:
            output = Path(directory)
            build_web_menu.emit_sdk(output, sdk)
            actual = {path.relative_to(output / "sdk").as_posix()
                      for path in (output / "sdk").rglob("*") if path.is_file()}
            expected = {"LICENSE", *(path.relative_to(installed / "dist").as_posix()
                                     for path in (installed / "dist").rglob("*.js"))}
            self.assertEqual(actual, expected)
            for name in expected:
                original = installed / name if name == "LICENSE" else installed / "dist" / name
                self.assertEqual((output / "sdk" / name).read_bytes(), original.read_bytes())
            self.assertIn("runtimeProtocol/runtimeClient.js", actual)

    def test_sdk_archive_rejects_wrong_integrity_unsafe_paths_and_links(self):
        with TemporaryDirectory() as directory:
            package = Path(directory) / "sdk.tgz"
            for name, symlink in [("package/dist/../../escape.js", False), ("package/dist/index.js", True)]:
                with self.subTest(name=name, symlink=symlink):
                    with open_tar(package, "w:gz") as archive:
                        member = TarInfo(name)
                        if symlink:
                            member.type = b"2"
                            member.linkname = "/outside.js"
                        archive.addfile(member, BytesIO())
                    with self.assertRaisesRegex(ValueError, "integrity check failed"):
                        build_web_menu.sdk_archive_files(package, {"version": "0.16.6", "integrity": ""})
                    digest = b64encode(sha512(package.read_bytes()).digest()).decode()
                    with self.assertRaisesRegex(ValueError, "Unexpected game-sdk archive entry"):
                        build_web_menu.sdk_archive_files(package, {"version": "0.16.6", "integrity": f"sha512-{digest}"})

    def test_sdk_emitter_refuses_output_symlink(self):
        with TemporaryDirectory() as directory:
            root = Path(directory)
            outside = root / "outside"
            outside.mkdir()
            (root / "sdk").symlink_to(outside, target_is_directory=True)
            with self.assertRaisesRegex(ValueError, "Unexpected game-sdk output symlink"):
                build_web_menu.emit_sdk(root, {PurePosixPath("runtimeProtocol/index.js"): b"export {}"})
            self.assertEqual(list(outside.iterdir()), [])


if __name__ == "__main__":
    unittest.main()

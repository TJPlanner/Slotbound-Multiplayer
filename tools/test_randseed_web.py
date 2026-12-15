"""Verify the artifact produced by npm run build."""

from hashlib import sha256
import json
from pathlib import Path
import re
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
        self.assertIn('href="randseed_loading.css"', html)
        self.assertIn('src="randseed_runtime.js"', html)
        self.assertIn('src="randseed_progress.js"', html)
        self.assertIn(f"const archiveSize = {(dist / 'game.data').stat().st_size};", html)
        self.assertIn("addEventListener('load', () => startGame()", html)
        self.assertNotRegex(html, r"<h1\b|<footer\b|Go Fullscreen|Powered By|Built with|loadingCanvas")
        expected = {
            "index.html", "icon.png", "game.js", "game.data", "love.js", "love.wasm",
            "theme/love.css", "theme/bg.png", "web_stage_music.js", "LOVEJS-LICENSE.txt", "randseed_runtime.js",
            "randseed_loading.css", "randseed_progress.js", *build_web_menu.RANDSEED_LOADING_ASSETS,
        }
        for name, original in build_web_menu.RANDSEED_LOADING_ASSETS.items():
            self.assertEqual((dist / name).read_bytes(), (root / "project/src/sprites/mainmenu" / original).read_bytes())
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
            self.assertNotIn("web-menu.flag", names)
            self.assertFalse(names.intersection(build_web_menu.STAGES))
            self.assertFalse(any(re.search(r"(^native/|\.(exe|dll)$|^web-(pas-|solo-smoke))", name) for name in names))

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


if __name__ == "__main__":
    unittest.main()

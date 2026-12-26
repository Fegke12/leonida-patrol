"""Synthetic fixture. No game code or assets required."""
import json
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from tools.overlay import install as app


class Overlay(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        base = Path(temp.name)
        self.root = base / "game"
        data = base / "data"
        data.mkdir()
        swap = patch.object(app, "DATA", data)
        swap.start()
        self.addCleanup(swap.stop)
        self.hud = self.root / app.HUD
        self.hud.parent.mkdir(parents=True)
        self.hud.write_bytes(b"preview")
        Path(str(self.hud) + ".ru-preview.bak").write_bytes(b"base")
        self.font = self.root / app.DRAW
        self.font.write_bytes(b"font\r\n")
        (data / "alpha.json").write_text("{}")
        (data / "vcpdfr_alpha.luau").write_text("return {}")
        changes = {app.HUD: [app.sha(b"base"), app.sha(b"base!"), [[4, 0, "!"]]],
                   "preview": app.sha(b"preview")}
        font = [app.sha(b"font\n"), app.sha(b"font!\n"), [[4, 0, "!"]]]
        (data / "changes.json").write_text(json.dumps(changes))
        (data / "font.json").write_text(json.dumps(font))
        for name in ("vcpdfr_dict.luau", "vcpdfr_ru.luau", "leonida_ru_glyphs.png",
                     "leonida_ru_glyphs_LICENSE.txt"):
            (data / name).write_bytes(b"fixture")
        manifest = {p.name: app.sha(p.read_bytes()) for p in data.iterdir()}
        (data / "manifest.json").write_text(json.dumps(manifest))
        self.start = self.snapshot()

    def snapshot(self):
        return {p.name: p.read_bytes() for p in self.hud.parent.iterdir()}

    def test_roundtrip(self):
        for mode, value in (("ru", b"base!"), ("en", b"base")):
            app.run(self.root, mode, check=True)
            self.assertFalse((self.root / ".vcpdfr-test-01").exists())
            app.run(self.root, mode)
            app.run(self.root, mode)
            self.assertEqual(value, self.hud.read_bytes())
            if mode == "ru":
                self.assertEqual(self.font.read_bytes(), b"font!\r\n")
            app.run(self.root, "restore")
            self.assertEqual(self.start, self.snapshot())

    def test_conflict(self):
        app.run(self.root, "ru")
        self.hud.write_bytes(b"edit")
        with self.assertRaises(ValueError):
            app.run(self.root, "restore")
        self.assertEqual(b"edit", self.hud.read_bytes())

    def test_wrong_version(self):
        self.font.write_bytes(b"other")
        with self.assertRaises(ValueError):
            app.run(self.root, "ru")
        self.assertEqual(self.hud.read_bytes(), b"preview")

    def test_partial_write(self):
        real = app.atomic

        def write(p, contents):
            if p == self.font.resolve():
                raise OSError("fixture")
            real(p, contents)

        with patch.object(app, "atomic", write), self.assertRaises(OSError):
            app.run(self.root, "ru")
        self.assertEqual(self.start, self.snapshot())

    def test_outside_scripts(self):
        with self.assertRaises(ValueError):
            app.safe(self.root, "scripts/../arbitrary")

    def test_previous_patch_requires_restore(self):
        app.run(self.root, "ru")
        state = self.root / ".vcpdfr-test-01/state.json"
        info = json.loads(state.read_text())
        info.pop("version")
        state.write_text(json.dumps(info))
        with self.assertRaises(ValueError):
            app.run(self.root, "ru")
        app.run(self.root, "restore")
        self.assertEqual(self.start, self.snapshot())

    def test_corrupt_payload_does_not_prevent_restore(self):
        app.run(self.root, "ru")
        (app.DATA / "vcpdfr_alpha.luau").write_bytes(b"damaged")
        with self.assertRaises(ValueError):
            app.run(self.root, "ru")
        app.run(self.root, "restore")
        self.assertEqual(self.start, self.snapshot())

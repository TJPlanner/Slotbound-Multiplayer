import unittest

from web_lua_keys import normalize_table_keys


class WebLuaKeysTests(unittest.TestCase):
    def test_table_keys_are_rewritten_without_altering_strings_or_comments(self):
        source = '-- menu.설정\nlocal menu = {설정 = [=[menu.설정]=], 종료 = "끝"}\nreturn menu.설정'
        expected = '-- menu.설정\nlocal menu = {["설정"] = [=[menu.설정]=], ["종료"] = "끝"}\nreturn menu["설정"]'
        self.assertEqual(normalize_table_keys(source, "menu.lua"), expected)

    def test_non_table_identifier_fails_with_file_context(self):
        with self.assertRaisesRegex(ValueError, "menu.lua: unsupported"):
            normalize_table_keys("local menu, 설정 = {}, false", "menu.lua")

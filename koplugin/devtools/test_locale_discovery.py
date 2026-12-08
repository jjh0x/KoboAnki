"""Exercise a third language without modifying the checkout or a real collection."""
from pathlib import Path
import shutil
import subprocess
import tempfile

dev = Path(__file__).resolve().parent


def run(body):
    subprocess.run(["luajit", "-e", """
package.path = "./stubs/?.lua;./kanki.koplugin/?.lua;" .. package.path
require("koreader_stubs")
local Settings = require("kanki/settings")
local system = "fr-CA"
G_reader_settings.readSetting = function() return system end
package.loaded.gettext = function(msg) return "host:" .. msg end
local lang = require("kanki/i18n")
local app = require("kanki/app")
local function find(code)
    for i, option in ipairs(lang.options()) do
        if option.code == code then return app:languageMenu()[i] end
    end
end
""" + body], cwd=tmp, check=True)


with tempfile.TemporaryDirectory() as tmp:
    root = Path(tmp) / "kanki.koplugin"
    shutil.copytree(dev.parent / "kanki.koplugin", root)
    shutil.copytree(dev / "stubs", Path(tmp) / "stubs")
    locales = root / "locales"
    for file in locales.glob("*.json"):
        if file.name != "zh_CN.json":
            file.unlink()
    run('assert(not find("fr") and lang.translate("Decks") == "host:Decks")')
    fr = locales / "fr.json"
    fr.write_text("""{
        "name":"Français", "aliases":["fr_BE"],
        "messages":{"Decks":"Paquets", "Language":"Langue", "Good":"Bon", "%1 min":"%1 min"},
        "intervals":{"d":"%1 j"}
    }""", encoding="utf-8")
    run("""
assert(find("fr").text == "Français" and lang.translate("Decks") == "Paquets")
assert(lang.translate("Undo") == "host:Undo")
system = "zh_CN"
find("fr").callback()
assert(Settings:get("language") == "fr" and find("fr").checked_func())
assert(lang.translate("Decks") == "Paquets" and lang.translate("Undo") == "Undo")
assert(lang.interval("<2d") == "<2 j" and lang.interval("3mo") == "3mo")
assert(system == "zh_CN" and require("gettext")("Decks") == "host:Decks")
""")
    (locales / "bad.json").write_text("{", encoding="utf-8")
    (locales / "._ghost.json").write_bytes(fr.read_bytes())
    (locales / "broken.json").write_text('{"name":"Broken","messages":{"%1 min":"%2"}}')
    run("""
Settings:set("language", "fr")
assert(lang.translate("Good") == "Bon" and not find("bad") and not find("._ghost"))
find("broken").callback()
assert(lang.translate("%1 min") == "%1 min")
""")
    fr.unlink()
    run("""
Settings:set("language", "fr")
assert(not find("fr") and lang.preference() == "auto")
system = "zh_CN.UTF-8"
assert(lang.translate("Decks") == "牌组")
""")
    shutil.rmtree(locales)
    run('assert(#lang.options() == 2 and lang.translate("Decks") == "host:Decks")')
print("Single-file discovery, overrides, fallbacks and removal OK")

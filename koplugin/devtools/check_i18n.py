"""Check JSON catalogs. Optionally pass the two Anki zh-CN directories to check Fluent IDs."""
import json
from pathlib import Path
import re
import sys

root = Path(__file__).resolve().parents[1] / "kanki.koplugin"


def unique(items):
    result = {}
    for key, value in items:
        assert key not in result, f"Duplicate key: {key}"
        result[key] = value
    return result


def slots(text):
    return sorted(re.findall(r"%[0-9]+", text))


def nonempty(text):
    return isinstance(text, str) and text.strip()


catalogs = {}
for path in sorted((root / "locales").glob("*.json")):
    if path.name.startswith("."):
        continue
    assert re.fullmatch(r"[A-Za-z][A-Za-z0-9_-]*", path.stem), path
    code = path.stem.lower().replace("-", "_")
    assert code not in ("en", "auto") and code not in catalogs, path
    cat = json.loads(path.read_text(encoding="utf-8"), object_pairs_hook=unique)
    catalogs[code] = cat
    assert nonempty(cat["name"]) and isinstance(cat["messages"], dict), path
    assert isinstance(cat.get("aliases", []), list) and all(map(nonempty, cat.get("aliases", []))), path
    for key, size in (("weekdays", 7), ("months", 12)):
        if key in cat:
            data = cat[key]
            assert isinstance(data, list) and len(data) == size and all(map(nonempty, data)), (path, key)
    for unit, text in cat.get("intervals", {}).items():
        assert unit in ("s", "m", "h", "d", "mo", "y") and slots(text) == ["%1"], (path, unit)
    for msg, text in cat["messages"].items():
        assert nonempty(text) and slots(msg) == slots(text), (path, msg)
    print(path.name, len(cat["messages"]), "messages")

# Simplified Chinese is the complete reference. Other locales can be contributed incrementally.
zh = catalogs["zh_cn"]
quoted = r'"(?:[^"\\]|\\.)*"'
for file in root.rglob("*.lua"):
    source = file.read_text(encoding="utf-8")
    literal = [json.loads(m) for m in re.findall(r'\b_\((' + quoted + r')\)', source)]
    literal.extend(re.findall(r'\b_\(\[\[(.*?)\]\]\)', source, re.S))
    for msg in literal:
        assert msg in zh["messages"], (file, msg)
if len(sys.argv) > 1:
    ftl = {}
    for folder in sys.argv[1:]:
        for file in Path(folder).glob("*.ftl"):
            ftl.update(re.findall(r"^([\w-]+) = (.+)$", file.read_text(encoding="utf-8"), re.M))
    for msg, key in zh["ankiFluent"].items():
        assert zh["messages"][msg] == ftl[key], key
    print(len(zh["ankiFluent"]), "Anki Fluent references verified")

"""Check Lua translation coverage. Pass paths to core/zh-CN and desktop/zh-CN to check Fluent IDs."""
from pathlib import Path
import json
import re
import sys

root = Path(__file__).resolve().parents[1] / 'kanki.koplugin'
catalog = root / 'kanki/zh_CN.lua'
quoted = r'"(?:[^"\\]|\\.)*"'
entry = re.compile(r'    \[(' + quoted + r')\] = (' + quoted + r'),(?: -- ([\w-]+))?')
strings = {}
ids = {}
for line in catalog.read_text(encoding='utf-8').splitlines():
    if not line.strip().startswith('['):
        continue
    match = entry.fullmatch(line)
    assert match, line
    key, value = map(json.loads, match.groups()[:2])
    assert key not in strings and value, key
    assert sorted(re.findall(r'%\d+', key)) == sorted(re.findall(r'%\d+', value)), key
    strings[key] = value
    if match[3]:
        ids[key] = match[3]
for file in root.rglob('*.lua'):
    text = file.read_text(encoding='utf-8')
    literal = [json.loads(m) for m in re.findall(r'\b_\((' + quoted + r')\)', text)]
    literal.extend(re.findall(r'\b_\(\[\[(.*?)\]\]\)', text, re.S))
    for msg in literal:
        assert msg in strings, (file, msg)
if len(sys.argv) > 1:
    ftl = {}
    for folder in sys.argv[1:]:
        for file in Path(folder).glob('*.ftl'):
            ftl.update(re.findall(r'^([\w-]+) = (.+)$', file.read_text(encoding='utf-8'), re.M))
    for msg, key in ids.items():
        assert strings[msg] == ftl[key], key
    print(len(ids), 'Anki Fluent references verified')
print(len(strings), 'entries, all static messages and placeholders covered')

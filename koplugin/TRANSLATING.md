# Adding a language

Add **one UTF-8 JSON file** to [kanki.koplugin/locales/](kanki.koplugin/locales/).
Use a locale code as the filename, for example `fr.json` or `pt_BR.json`.
Restart KOReader, then open **Anki → Settings → Language**. The native language
name appears automatically. No registry, Rust rebuild, or translation compiler
is needed. When updating a device, keep a copy of any local-only files.

A minimal, deliberately partial example for `fr.json`:

```json
{
  "name": "Français",
  "messages": {
    "Language": "Langue",
    "Decks": "Paquets",
    "Show answer": "Afficher la réponse",
    "%1 cards": "%1 cartes"
  },
  "intervals": { "d": "%1 j", "mo": "%1 mois" }
}
```

- **Required** — `name` is the language's own name. The keys in `messages` are
  the exact English originals, including punctuation and line breaks. Preserve
  numbered arguments such as `%1`, even when changing their order. Use `\n`
  inside multiline messages. Keep both singular and plural keys when present.
- **Optional** — `aliases` is a list of extra locale codes. Matching ignores
  case, hyphens versus underscores and encoding suffixes. Exact file names
  take priority. A base file such as `fr.json` also handles `fr_CA` unless a
  more specific match exists. The codes `auto` and `en` are built in.
- **Optional** — `intervals` maps `s`, `m`, `h`, `d`, `mo`, `y` to display
  templates with one `%1`. Unknown intervals pass through unchanged.
  For dates, supply seven `weekdays` starting on Sunday, twelve `months`
  starting with January and a translation of `%1 %2 %3` (weekday, day, month).
- See [zh_CN.json](kanki.koplugin/locales/zh_CN.json) for all messages.
  Its `ankiFluent` map records source identifiers for borrowed Anki text.
  Omit it for original translations. Credit any third-party translations
  and comply with their licence.
- With an explicit language, missing messages fall back to English. In
  **Follow KOReader** mode they use the host's gettext fallback. The plugin
  never calls the host's global `changeLang` or `loadMO`. See
  [KOReader discussion #14896](https://github.com/koreader/koreader/discussions/14896).
- This format supports the existing singular/other choices. Languages with
  additional plural forms or right-to-left layout may need further UI work.
  Deck names, card contents and raw server responses are not translated.

## Check your contribution

From the repository root, run `python3 koplugin/devtools/check_i18n.py`.
For runtime tests, set up [the Lua test dependencies](devtools/README.md), then run:

```sh
cd koplugin/devtools
luajit test_i18n.lua
python3 test_locale_discovery.py
```

The discovery test creates a temporary plugin copy, adds and removes one
French catalog, and checks menu selection, fallbacks and malformed files.
It does not touch a real device or account. Check the actual display for
truncation, especially on answer buttons, in both screen orientations.

#!/usr/bin/env python3
"""Translations of Lunaria's own texts.

    python3 tools/translations.py             update everything (generate.py runs it too)
    python3 tools/translations.py --check     only look for mistakes (CI)

One file per language, translations/<language>.po. To add a language, create an
empty one and run this script: it lists every text to translate. It collects
    - i18n("..."), i18nc, i18np, i18ncp in the QML files, and i18nd("lunaria", ...)
      where a file is not part of a widget (the wallpaper settings);
    - QT_TR_NOOP("...") in the lists whose texts are translated when shown;
    - the names and descriptions of the packages and .desktop files.
Then it writes translations/locale/<language>/LC_MESSAGES/lunaria.mo, installed
by install.d/47-translations.sh, and the "Name[fr]" entries of the packages.
A text without a translation is shown in English."""
import ast
import glob
import json
import os
import re
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lunaria.common import ROOT, read, write  # noqa: E402

CODE = ("plasmoids", "settings", "wallpaper-plugin", "kwin-tabbox", "kwin-scripts", "krunner", "lockscreen",
        "sddm", "shell", "look-and-feel")
PACKAGES = ("plasmoids/*/metadata.json", "settings/*/metadata.json", "wallpaper-plugin/*/metadata.json",
            "kwin-effects/*/metadata.json", "kwin-scripts/*/metadata.json", "kwin-tabbox/*/metadata.json",
            "look-and-feel/*/metadata.json", "desktoptheme/*/metadata.json", "wallpapers/*/metadata.json")
ENTRIES = ("settings/*.desktop", "plasmoids/*/contents/notify/*.notifyrc", "color-schemes/*.colors",
           "aurorae/*/metadata.desktop")
JSON_KEYS = ("Name", "Description")
# X-Lunaria-*: read by toggle-dnd.sh
ENTRY_KEYS = r"Name|GenericName|Comment|Keywords|X-Lunaria-\w+"
# plural rules: https://www.gnu.org/software/gettext/manual/html_node/Plural-forms.html
PLURALS = {"fr": "nplurals=2; plural=(n > 1);", "pt": "nplurals=2; plural=(n > 1);"}
STRING = r'"(?:[^"\\\n]|\\.)*"'


def paths(*patterns):
    return sorted(os.path.relpath(p, ROOT) for pattern in patterns for p in glob.glob(os.path.join(ROOT, pattern)))


# ---------------------------------------------------------------- collect
def collect():
    """{(context or None, text, plural or None): [files]}, in a stable order."""
    found = {}

    def add(rel, text, context=None, plural=None):
        if text:
            files = found.setdefault((context, text, plural), [])
            if rel not in files:
                files.append(rel)

    call = re.compile(rf'\bi18n(d?)(c?)(p?)\(\s*({STRING}(?:\s*,\s*{STRING}){{0,3}})|\bQT_TR_NOOP\(\s*({STRING})')
    for folder in CODE:
        for base, dirs, files in os.walk(os.path.join(ROOT, folder)):
            dirs.sort()
            for name in sorted(files):
                if not name.endswith((".qml", ".js")):
                    continue
                rel = os.path.relpath(os.path.join(base, name), ROOT)
                for d, c, p, args, noop in call.findall(read(rel)):
                    if noop:
                        add(rel, ast.literal_eval(noop))
                        continue
                    words = [ast.literal_eval(a) for a in re.findall(STRING, args)]
                    if d and words.pop(0) != "lunaria":
                        continue            # a text of KDE, translated by KDE
                    if not words:
                        continue            # i18nd("lunaria", variable): see QT_TR_NOOP
                    context = words.pop(0) if c else None
                    add(rel, words[0], context, words[1] if p else None)
    for rel in paths(*PACKAGES):
        plugin = json.loads(read(rel))["KPlugin"]
        for key in JSON_KEYS:
            add(rel, plugin.get(key))
    for rel in paths(*ENTRIES):
        for _, text in re.findall(rf"^({ENTRY_KEYS})=(.*)$", read(rel), re.M):
            add(rel, text)
    return found


# ---------------------------------------------------------------- .po files
def parse(rel):
    """(header, {(context, text, plural): [translations]})"""
    entries, header = {}, ""
    for block in re.split(r"\n\s*\n", read(rel)):
        fields, current = {}, None
        for line in block.splitlines():
            m = re.match(rf'(msg\w+(?:\[\d+\])?)\s+({STRING})\s*$|({STRING})\s*$', line.strip())
            if m and m[1]:
                current = m[1]
                fields[current] = ast.literal_eval(m[2])
            elif m and current:
                fields[current] += ast.literal_eval(m[3])
            elif line.strip() and not line.startswith("#"):
                sys.exit(f"{rel}: cannot read this line: {line}")
        if "msgid" not in fields:
            continue
        forms = [fields[k] for k in sorted(fields) if k.startswith("msgstr")]
        if fields["msgid"] == "":
            header = forms[0]
        else:
            entries[(fields.get("msgctxt"), fields["msgid"], fields.get("msgid_plural"))] = forms
    return header, entries


def quote(text):
    return '"' + text.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n") + '"'


def merge(language, found):
    """Rewrites a .po file: new texts are added, old ones removed. Returns the
    header and the translations."""
    rel = f"translations/{language}.po"
    header, old = parse(rel)
    if not header:
        header = (f"Language: {language}\nMIME-Version: 1.0\nContent-Type: text/plain; charset=UTF-8\n"
                  "Content-Transfer-Encoding: 8bit\n"
                  f"Plural-Forms: {PLURALS.get(language, 'nplurals=2; plural=(n != 1);')}\n")
    count = int(re.search(r"nplurals=(\d+)", header)[1])
    out = ["# Lunaria. Written by tools/translations.py: only change the msgstr lines.\n"
           'msgid ""\nmsgstr ""\n' + "\n".join(quote(line + "\n") for line in header.splitlines())]
    entries = {}
    for key, files in found.items():
        context, text, plural = key
        forms = old.get(key) or [""] * (count if plural else 1)
        entries[key] = forms
        lines = [f"#: {f}" for f in files]
        lines += [f"msgctxt {quote(context)}"] if context else []
        lines.append(f"msgid {quote(text)}")
        if plural:
            lines.append(f"msgid_plural {quote(plural)}")
            lines += [f"msgstr[{i}] {quote(f)}" for i, f in enumerate(forms)]
        else:
            lines.append(f"msgstr {quote(forms[0])}")
        out.append("\n".join(lines))
    write(rel, "\n\n".join(out) + "\n")
    return header, entries


def compile_mo(language, header, entries):
    """The binary file gettext reads: sorted texts, and no date, so that the same
    translations always give the same bytes."""
    texts = {b"": header.encode()}
    for (context, text, plural), forms in entries.items():
        if all(forms):
            key = (context + "\x04" if context else "") + text + ("\0" + plural if plural else "")
            texts[key.encode()] = "\0".join(forms).encode()
    keys = sorted(texts)
    n, start = len(keys), 28
    offset = start + 16 * n
    tables, data = [], b""
    for blobs in (keys, [texts[k] for k in keys]):
        for blob in blobs:
            tables.append(struct.pack("<II", len(blob), offset + len(data)))
            data += blob + b"\0"
    path = os.path.join(ROOT, f"translations/locale/{language}/LC_MESSAGES/lunaria.mo")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(struct.pack("<7I", 0x950412DE, 0, n, start, start + 8 * n, 0, 0) + b"".join(tables) + data)


# ---------------------------------------------------------------- packages
def localize(catalogs):
    """Writes the "Name[fr]" entries before (JSON) or after (.desktop) the English ones."""
    def translations(text):
        for language, entries in catalogs.items():
            forms = entries.get((None, text, None))
            if forms and forms[0] and forms[0] != text:
                yield language, forms[0]

    for rel in paths(*PACKAGES):
        text = re.sub(rf'^\s*"(?:{"|".join(JSON_KEYS)})\[\w+\]": .*\n', "", read(rel), flags=re.M)
        plugin = json.loads(text)["KPlugin"]
        for key in JSON_KEYS:
            if not plugin.get(key):
                continue
            line = re.compile(rf'^(\s*)"{key}": {re.escape(json.dumps(plugin[key], ensure_ascii=False))}', re.M)
            added = "".join(f'"{key}[{language}]": {json.dumps(t, ensure_ascii=False)},\n\\1' for language, t in
                            ((a, b.replace("\\", "\\\\")) for a, b in translations(plugin[key])))
            text = line.sub(lambda m: m.expand("\\1" + added) + m[0].lstrip(), text, count=1)
        write(rel, text)
    for rel in paths(*ENTRIES):
        text = re.sub(rf"^(?:{ENTRY_KEYS})\[\w+\]=.*\n", "", read(rel), flags=re.M)
        write(rel, re.sub(rf"^({ENTRY_KEYS})=(.*)$", lambda m: m[0] + "".join(
            f"\n{m[1]}[{language}]={t}" for language, t in translations(m[2])), text, flags=re.M))


# ---------------------------------------------------------------- check
def check(found, languages):
    """A translation must keep the %1 of its text; one that is missing is only reported."""
    bad = 0
    for language in languages:
        header, entries = parse(f"translations/{language}.po")
        count = int(re.search(r"nplurals=(\d+)", header)[1])
        done = 0
        for key in found:
            forms = entries.get(key) or [""]
            done += all(forms)
            wanted = set(re.findall(r"%\d", key[1] + (key[2] or "")))
            for form in filter(None, forms):
                got = set(re.findall(r"%\d", form))
                # the singular may say "one" instead of %1
                if got != wanted and not (key[2] and got < wanted and form is forms[0]):
                    print(f"::error::{language}: \"{key[1]}\" and \"{form}\" do not have the same %1, %2...")
                    bad = 1
            if key[2] and len(forms) != count and any(forms):
                print(f"::error::{language}: \"{key[1]}\" needs {count} forms")
                bad = 1
        print(f"{language}: {done} of {len(found)} texts translated")
    return bad


def main():
    found = collect()
    languages = [os.path.basename(p)[:-3] for p in paths("translations/*.po")]
    if "--check" in sys.argv:
        sys.exit(check(found, languages))
    catalogs = {}
    for language in languages:
        header, catalogs[language] = merge(language, found)
        compile_mo(language, header, catalogs[language])
    localize(catalogs)


if __name__ == "__main__":
    main()

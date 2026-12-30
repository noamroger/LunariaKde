#!/usr/bin/env python3
"""Check that the text of every Kvantum widget can be read in every state.

For each section of a .kvconfig, the middle of the drawing used in the normal,
focused, pressed and toggled states is rendered with rsvg-convert on the window
colour, then compared with the text colour of that state (WCAG contrast).
Without argument, the text colours of the color schemes and of the editor themes
are checked as well.

    tools/check-contrast.py [theme folder or .colors file ...]     (default: kvantum/*)
"""
import configparser
import glob
import io
import json
import os
import re
import subprocess
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MINIMUM = 4.5
STATES = {"normal": "normal", "focus": "focused", "press": "pressed", "toggle": "toggled"}
# drawn without any text on them
TEXTLESS = {"Slider", "SliderCursor", "ScrollbarSlider", "ProgressbarContents"}
NAMED = {"white": "#ffffff", "black": "#000000"}


def rgb(text):
    text = NAMED.get(text, text).lstrip("#")
    return tuple(int(text[i:i + 2], 16) for i in (0, 2, 4))


def luminance(c):
    v = [x / 255 / 12.92 if x / 255 <= 0.03928 else ((x / 255 + 0.055) / 1.055) ** 2.4 for x in c]
    return 0.2126 * v[0] + 0.7152 * v[1] + 0.0722 * v[2]


def contrast(a, b):
    hi, lo = sorted((luminance(a), luminance(b)), reverse=True)
    return (hi + 0.05) / (lo + 0.05)


def middle(svg, element, background):
    """Colour in the middle of an SVG element drawn on the window."""
    png = subprocess.run(["rsvg-convert", "--export-id", element, "-z", "4", svg],
                         check=True, capture_output=True).stdout
    im = Image.open(io.BytesIO(png)).convert("RGBA")
    page = Image.new("RGBA", im.size, background + (255,))
    page.alpha_composite(im)
    return page.getpixel((im.width // 2, im.height // 2))[:3]


def check(folder):
    name = os.path.basename(folder.rstrip("/"))
    svg = f"{folder}/{name}.svg"
    conf = configparser.RawConfigParser(strict=False, delimiters=("=",))
    conf.optionxform = str
    conf.read(f"{folder}/{name}.kvconfig", encoding="utf-8")
    with open(svg, encoding="utf-8") as f:
        ids = set(re.findall(r'\bid="([^"]+)"', f.read()))
    window = rgb(conf["GeneralColors"]["window.color"][:7])

    def get(section, key):
        while section and conf.has_section(section):
            if conf.has_option(section, key):
                return conf.get(section, key)
            section = conf.get(section, "inherits", fallback=None)
        return None

    bad = 0
    for section in conf.sections():
        element = conf.get(section, "interior.element", fallback=None)
        if not element or section in TEXTLESS or get(section, "interior") == "false":
            continue
        for key, state in STATES.items():
            text = get(section, f"text.{key}.color")
            if not text or f"{element}-{state}" not in ids:
                continue
            back = middle(svg, f"{element}-{state}", window)
            ratio = contrast(rgb(text), back)
            if ratio < MINIMUM:
                bad += 1
                print(f"{name}: [{section}] text.{key}.color={text} on #%02x%02x%02x: {ratio:.2f}" % back)
    return bad


def check_scheme(path):
    conf = configparser.RawConfigParser(strict=False, delimiters=("=",))
    conf.optionxform = str
    conf.read(path, encoding="utf-8")
    bad = 0
    for section in conf.sections():
        if not section.startswith("Colors:"):
            continue
        keys = {k: tuple(int(n) for n in v.split(",")) for k, v in conf[section].items()}
        for back in ("BackgroundNormal", "BackgroundAlternate"):
            for key, color in keys.items():
                ratio = contrast(color, keys[back])
                if key.startswith("Foreground") and ratio < MINIMUM:
                    bad += 1
                    print(f"{os.path.basename(path)}: [{section}] {key} on {back}: {ratio:.2f}")
    return bad


def check_editor(path):
    with open(path, encoding="utf-8") as f:
        theme = json.load(f)
    editor, bad = theme["editor-colors"], 0
    styles = dict(theme["text-styles"])
    for custom in theme["custom-styles"].values():
        styles.update(custom)
    for name, style in styles.items():
        own = style.get("background-color")
        backs = [own] if own else [editor["BackgroundColor"], editor["CurrentLine"]]
        pairs = [(style["text-color"], b) for b in backs] + [(style["selected-text-color"], editor["TextSelection"])]
        for text, back in pairs:
            ratio = contrast(rgb(text), rgb(back))
            if ratio < MINIMUM:
                bad += 1
                print(f"{os.path.basename(path)}: {name} {text} on {back}: {ratio:.2f}")
    return bad


if __name__ == "__main__":
    folders = sys.argv[1:] or sorted(glob.glob(f"{ROOT}/kvantum/Kv*/"))
    problems = sum(check_scheme(f) if f.endswith(".colors") else check(f) for f in folders)
    if not sys.argv[1:]:
        problems += sum(check_scheme(f) for f in sorted(glob.glob(f"{ROOT}/color-schemes/*.colors")))
        problems += sum(check_editor(f) for f in sorted(glob.glob(f"{ROOT}/apps/editor-themes/*.theme")))
    print("ok" if not problems else f"{problems} unreadable text colours (contrast under {MINIMUM})")
    sys.exit(bool(problems))

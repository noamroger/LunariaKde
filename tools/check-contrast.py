#!/usr/bin/env python3
"""Check that the text of every Kvantum widget can be read in every state.

For each section of a .kvconfig, the middle of the drawing used in the normal,
focused, pressed and toggled states is rendered with rsvg-convert on the window
colour, then compared with the text colour of that state (WCAG contrast).

    tools/check-contrast.py [theme folder ...]     (default: kvantum/*)
"""
import configparser
import glob
import io
import os
import re
import subprocess
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MINIMUM = 3.0
STATES = {"normal": "normal", "focus": "focused", "press": "pressed", "toggle": "toggled"}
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
        if not element or get(section, "interior") == "false":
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


if __name__ == "__main__":
    folders = sys.argv[1:] or sorted(glob.glob(f"{ROOT}/kvantum/Kv*/"))
    problems = sum(check(f) for f in folders)
    print("ok" if not problems else f"{problems} unreadable text colours (contrast under {MINIMUM})")
    sys.exit(bool(problems))

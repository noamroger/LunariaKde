"""Global themes (look-and-feel/): the bar layout and the default settings.

The layout script is the parts of tools/layout.d/ joined in the order of their
names, so that each part of the bar has a file of its own."""
import glob
import os

from .common import ROOT, read, write

VARIANTS = {
    "org.lunaria.desktop": {
        "SCHEME": "LunariaLight", "STYLE": "kvantum", "ICONS": "Lunaria", "DECORATION": "Lunaria", "WALLPAPER": "LunariaArc"},
    "org.lunaria.desktop.dark": {
        "SCHEME": "LunariaDark", "STYLE": "kvantum-dark", "ICONS": "Lunaria-Dark", "DECORATION": "LunariaDark", "WALLPAPER": "LunariaArcNight"},
}


def fill(text, values):
    for name, value in values.items():
        text = text.replace(f"@{name}@", value)
    return text


def generate():
    parts = sorted(glob.glob(os.path.join(ROOT, "tools", "layout.d", "[0-9][0-9]-*.js")))
    layout = "\n".join(read(p) for p in parts)
    defaults = read("tools/templates/defaults")
    for package, values in VARIANTS.items():
        values = dict(values, PACKAGE=package)
        base = f"look-and-feel/{package}/contents"
        write(f"{base}/layouts/org.kde.plasma.desktop-layout.js", fill(layout, values))
        write(f"{base}/defaults", fill(defaults, values))

#!/usr/bin/env python3
"""Refreshes phosphor.json, the glyphs used by tools/lunaria/symbols.py.

    curl -fsSL https://registry.npmjs.org/@phosphor-icons/core/-/core-2.1.1.tgz | tar xz -C /tmp
    python3 tools/icon-src/update.py /tmp/package
"""
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
from lunaria import symbols  # noqa: E402


def main(package):
    out = {"bold": {}, "fill": {}}
    missing = []
    for glyph, weight in symbols.used():
        try:
            with open(os.path.join(package, "assets", weight, f"{glyph}-{weight}.svg")) as f:
                out[weight][glyph] = " ".join(re.findall(r' d="([^"]+)"', f.read()))
        except FileNotFoundError:
            missing.append(f"{glyph}.{weight}")
    if missing:
        sys.exit("Not in Phosphor: " + ", ".join(missing))
    with open(symbols.SRC, "w") as f:
        json.dump(out, f, indent=0, sort_keys=True)
        f.write("\n")
    print(sum(map(len, out.values())), "glyphs")


if __name__ == "__main__":
    main(sys.argv[1])

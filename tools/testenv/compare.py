#!/usr/bin/env python3
"""compare.py OLD_PREFIX NEW_PREFIX [--ignore X,Y,W,H]...: compares the pictures
of two testenv.sh shot runs. Prints the share of pixels that differ and the
area they are in, and writes <new>-<name>.diff.png when there is a difference."""
import glob
import sys

from PIL import Image, ImageChops, ImageDraw

args = sys.argv[1:]
ignore = []
while "--ignore" in args:
    i = args.index("--ignore")
    ignore.append(tuple(int(v) for v in args[i + 1].split(",")))
    del args[i:i + 2]
old, new = args
for path in sorted(glob.glob(f"{old}-*.png")):
    name = path[len(old) + 1:-4]
    try:
        a, b = Image.open(path).convert("RGB"), Image.open(f"{new}-{name}.png").convert("RGB")
    except FileNotFoundError:
        print(f"{name:12} missing in {new}")
        continue
    for im in (a, b):
        for x, y, w, h in ignore:
            ImageDraw.Draw(im).rectangle((x, y, x + w, y + h), fill="black")
    if a.size != b.size:
        print(f"{name:12} sizes differ: {a.size} {b.size}")
        continue
    # differences under 8/255 are dithering and blur noise
    diff = ImageChops.difference(a, b).convert("L").point(lambda v: 255 if v > 8 else 0)
    n = diff.histogram()[255]
    print(f"{name:12} {100 * n / (a.width * a.height):6.2f} %  {diff.getbbox() or ''}")
    if n:
        diff.save(f"{new}-{name}.diff.png")

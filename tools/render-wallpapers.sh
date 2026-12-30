#!/usr/bin/env bash
# Renders tools/wallpaper-src/*.svg to 4K pictures in wallpapers/<Package>/contents/images/.
#   tools/render-wallpapers.sh [NAME...]      all of them, or only these (Arc, ArcNight...)
# JPEG, with a faint grain that hides the steps of the gradients; the one the
# lock and login screens copy (PNG in tools/lunaria/wallpapers.py) stays a PNG.
# Needs Node.js, Playwright with Chromium (npm i -g playwright && npx playwright
# install chromium), and Python with Pillow and NumPy.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
node - "$ROOT/tools/wallpaper-src" "$TMP" "$@" <<'JS'
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');
const [src, out, ...only] = process.argv.slice(2);
(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 3840, height: 2160 } });
  for (const file of fs.readdirSync(src)) {
    const name = path.basename(file, '.svg');
    if (!file.endsWith('.svg') || (only.length && !only.includes(name))) continue;
    await page.setContent(`<html><body style="margin:0">${fs.readFileSync(path.join(src, file), 'utf8')}</body></html>`);
    await page.screenshot({ path: path.join(out, name + '.png') });
  }
  await browser.close();
})();
JS
python3 - "$ROOT" "$TMP" <<'PY'
import glob
import os
import sys

import numpy
from PIL import Image

root, tmp = sys.argv[1:]
sys.path.insert(0, os.path.join(root, "tools"))
from lunaria.wallpapers import PNG

for path in sorted(glob.glob(tmp + "/*.png")):
    name = os.path.basename(path)[:-4]
    folder = f"{root}/wallpapers/Lunaria{name}/contents/images"
    os.makedirs(folder, exist_ok=True)
    picture = Image.open(path).convert("RGB")
    if name == PNG:
        picture.save(f"{folder}/3840x2160.png", optimize=True)
    else:
        pixels = numpy.asarray(picture).astype(numpy.int16)
        pixels += numpy.random.default_rng(1).integers(-1, 2, pixels.shape[:2] + (1,), numpy.int16)
        Image.fromarray(pixels.clip(0, 255).astype("uint8")).save(
            f"{folder}/3840x2160.jpg", quality=93, subsampling=0, optimize=True, progressive=True)
    print("rendered", name)
PY

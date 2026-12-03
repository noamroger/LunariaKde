#!/usr/bin/env bash
# Renders tools/wallpaper-src/*.svg to 4K PNGs in wallpapers/<Package>/contents/images/.
# Needs Node.js and Playwright with Chromium (npm i -g playwright && npx playwright install chromium).
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
node - "$ROOT" <<'JS'
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');
const root = process.argv[2];
(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 3840, height: 2160 } });
  for (const file of fs.readdirSync(path.join(root, 'tools/wallpaper-src'))) {
    if (!file.endsWith('.svg')) continue;
    const name = path.basename(file, '.svg');
    const out = path.join(root, 'wallpapers', 'Lunaria' + name, 'contents', 'images');
    fs.mkdirSync(out, { recursive: true });
    const svg = fs.readFileSync(path.join(root, 'tools/wallpaper-src', file), 'utf8');
    await page.setContent(`<html><body style="margin:0">${svg}</body></html>`);
    await page.screenshot({ path: path.join(out, '3840x2160.png'), clip: { x: 0, y: 0, width: 3840, height: 2160 } });
    console.log('rendered', name);
  }
  await browser.close();
})();
JS

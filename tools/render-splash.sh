#!/usr/bin/env bash
# Renders tools/splash-src/<variant>/*.svg to PNG files in the splash folder of
# each global theme (light: org.lunaria.desktop, dark: org.lunaria.desktop.dark).
# Needs Node.js and Playwright with Chromium (npm i -g playwright && npx playwright install chromium).
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
node - "$ROOT" <<'JS'
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');
const root = process.argv[2];
const packages = { light: 'org.lunaria.desktop', dark: 'org.lunaria.desktop.dark' };
(async () => {
  const browser = await chromium.launch();
  for (const [variant, pkg] of Object.entries(packages)) {
    const src = path.join(root, 'tools/splash-src', variant);
    const out = path.join(root, 'look-and-feel', pkg, 'contents', 'splash', 'images');
    fs.mkdirSync(out, { recursive: true });
    for (const file of fs.readdirSync(src)) {
      if (!file.endsWith('.svg')) continue;
      const svg = fs.readFileSync(path.join(src, file), 'utf8');
      const w = Number(svg.match(/width="(\d+)"/)[1]);
      const h = Number(svg.match(/height="(\d+)"/)[1]);
      const page = await browser.newPage({ viewport: { width: w, height: h } });
      await page.setContent(`<html><body style="margin:0;background:transparent">${svg}</body></html>`);
      // the full-screen sky is a JPEG (a PNG of it weighs ten times more)
      const opaque = file === 'background.svg';
      await page.screenshot({ path: path.join(out, file.replace('.svg', opaque ? '.jpg' : '.png')),
                              type: opaque ? 'jpeg' : 'png', quality: opaque ? 92 : undefined,
                              omitBackground: !opaque, clip: { x: 0, y: 0, width: w, height: h } });
      await page.close();
      console.log('rendered', variant, file);
    }
  }
  await browser.close();
})();
JS

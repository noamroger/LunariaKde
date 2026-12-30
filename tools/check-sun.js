// Checks the hours of the dynamic wallpaper (CI): node tools/check-sun.js
const fs = require("fs");
const path = require("path");
const assert = require("assert");
const file = path.join(__dirname, "../wallpaper-plugin/org.lunaria.dynamic/contents/ui/sun.js");
const sun = new Function(fs.readFileSync(file, "utf8").replace(".pragma library", "") + "; return { times, moment };")();

process.env.TZ = "UTC";
const near = (a, b, what) => assert(Math.abs(a - b) <= 4, `${what}: ${a.toFixed(1)} instead of ${b}`);
const at = (h, m) => h * 60 + m;
let t = sun.times(new Date(2026, 5, 21), 48.8667, 2.3333);      // Paris, UTC
near(t.sunrise, at(3, 47), "Paris, June, sunrise"); near(t.sunset, at(19, 58), "Paris, June, sunset");
t = sun.times(new Date(2026, 11, 21), 48.8667, 2.3333);
near(t.sunrise, at(7, 41), "Paris, December, sunrise"); near(t.sunset, at(15, 56), "Paris, December, sunset");
t = sun.times(new Date(2026, 11, 21), -33.8667, 151.2167);      // Sydney: sunrise the evening before in UTC
near(t.sunrise, at(18, 41), "Sydney, December, sunrise"); near(t.sunset, at(9, 5), "Sydney, December, sunset");
assert.equal(sun.times(new Date(2026, 5, 21), 69.65, 18.95).always, "day");
assert.equal(sun.times(new Date(2026, 11, 21), 69.65, 18.95).always, "night");

// around the clock: the right picture, and never a jump
const weight = (s, name) => (s.from === name ? 1 - s.mix : 0) + (s.to === name ? s.mix : 0);
for (const [rise, set] of [[450, 1170], [521, 1018], [230, 1320], [700, 760], [200, 150], [1121, 545]]) {
  const s = { sunrise: rise, sunset: set };
  const day = (set - rise + 1440) % 1440;
  assert.equal(sun.moment((rise + day / 2) % 1440, s).to, "day", `noon ${rise} ${set}`);
  assert.equal(sun.moment((rise + day / 2 + 720) % 1440, s).to, "night", `midnight ${rise} ${set}`);
  assert.equal(sun.moment(set, s).from, "evening", `sunset ${rise} ${set}`);
  for (let m = 0; m < 1440; m += 0.5) {
    const a = sun.moment(m, s), b = sun.moment((m + 0.5) % 1440, s);
    for (const p of ["day", "evening", "night"])
      assert(Math.abs(weight(a, p) - weight(b, p)) < 0.08, `jump at ${m} for ${rise}-${set}`);
  }
}
console.log("ok: hours of the dynamic wallpaper");

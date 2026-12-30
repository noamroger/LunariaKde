### Added
- **The wallpaper follows the sun.** The new *Lunaria Dynamic* wallpaper goes
  from day to evening to night, slowly, at the real sunrise and sunset of your
  time zone. They are computed on your computer: nothing is sent or downloaded.
  The dark version stays dark all day, one step deeper at night.
- **Five sets, each with a day, evening, night and midnight picture**: Arc
  (default), Halo, Clouds, and two new original ones, **Dunes** and **Silk**.
  Choose in *Configure Desktop and Wallpaper*, or install with
  `--wallpaper dunes`. You can also set your own hours or keep one moment.
  Every picture is in Plasma's own list too, as a fixed wallpaper.
- **Rounded screen corners**, an option of the same page (`--screen-corners`).

### Changed
- An update keeps the wallpaper you chose, one per screen, instead of putting
  Arc back. Arc and Arc Night set by an older Lunaria become dynamic.
- Three times as many wallpapers in a third less space: they are JPEG now.

### For developers
- `wallpaper-plugin/org.lunaria.dynamic/` is the plugin. `sun.js` decides which
  picture to show and `tools/check-sun.js` tests it.
- A new set is one drawing function in `SETS` of `tools/lunaria/wallpapers.py`,
  then `tools/render-wallpapers.sh NAME`.

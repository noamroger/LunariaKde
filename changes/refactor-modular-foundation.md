### Fixed
- **Black desktop without a bar after a reinstall.** Installing Lunaria again in
  a running session could leave a black desktop until the next login: the layout
  gave Plasma a wallpaper path that does not exist, and Plasma waits for the
  wallpaper before it shows the bar.
- **Uninstalling after an update.** `uninstall.sh` restored the settings saved by
  the last install, which were Lunaria's own after an update: the bar kept
  widgets that were gone. It now restores the settings from before Lunaria.

### Changed
- `install.sh --help` lists every option.

### For developers
- The installer is split into modules (`install.d/`), each with its own install
  and remove functions.
- One file for colours, opacities, radii and durations
  (`tools/lunaria/tokens.py`), read by one generator per part of the theme. The
  widgets, the lock screen and the login screen share a QML kit made from it
  (`tools/qml/`).
- The bar layout has one source for the light and dark themes (`tools/layout.d/`).
- Any file of Plasma's shell package can be replaced or patched (`shell/`).
- A test session in Docker, X11 or Wayland, that installs the theme, takes
  pictures and compares two versions (`tools/testenv/`).

### Added
- **Lunaria Settings: every choice in one window, without a terminal.** Open it
  from the launcher, or in System Settings under Appearance & Style. It sets
  light, dark or automatic, the accent colour, the transparency, the density, the
  wallpaper, the launcher logo, the bar, the status pill, the animations,
  Alt+Tab, the clock of the lock screen, and it updates Lunaria.
- **Accent colour.** Seven more colours, or your own. It reaches the bar and its
  popups, the KDE and GTK apps, the lock and logout screens, the loading screen,
  and the login screen when you ask for it.
- **Transparency and density.** More, standard or no transparency; a compact,
  standard or roomy bar, with buttons and lists to match in the KDE apps.
- **Meta+N turns "Do not disturb" on and off.** The keys can be changed in
  System Settings, under Shortcuts.
- `--defaults` forgets your choices and installs Lunaria as new. `--gtk`,
  `--icons`, `--sddm` and the like undo an earlier `--no-…` option.

- **An update that fails puts the previous version back,** with your settings:
  no connection, damaged download, error, or window closed in the middle. Lunaria
  Settings shows how the last update went.
- A very light or very dark accent colour of your own is adjusted, so that words
  and symbols on it stay readable.

### Changed
- **An update keeps your choices.** Options such as `--union`, `--no-gtk` or
  `--firefox` are remembered, and so are light, dark or automatic mode, the
  launcher logo, another Alt+Tab switcher, the height and place of the bar and
  the settings of the Lunaria widgets. Choices are in `~/.config/lunariarc`.
- Turning off the GTK or Firefox theme now removes it at the next update.
- The menu of the one-line install has an "Update" choice that keeps everything.

### Fixed
- Updating no longer puts the default logo back in the launcher.
- Updating without `--union` no longer goes back to Kvantum.

- `--no-download` keeps the DM Sans font and the Bibata cursor when they are
  already installed.
- Windows that change their size while they open no longer leave blurred pieces
  on the desktop.

### For developers
- `tools/check-accents.sh` (in CI) checks the contrast of the whole theme with
  light, dark and vivid accents.
- `settings/` holds the app (`org.lunaria.settings`), `lunaria-settings.sh`, which
  also works in a terminal, and `look.sh`, which writes the accent, transparency
  and density in the installed files. Their colours come from
  `tools/lunaria/settings.py`.
- Modules have a new hook, `NN_recall`, and `remember VARIABLE` keeps an option
  from one update to the next ([how](install.d/README.md)).

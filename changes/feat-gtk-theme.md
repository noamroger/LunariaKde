### Added
- **GTK apps follow Lunaria.** GTK 3, GTK 4 and libadwaita apps (GNOME
  Calculator, Thunar, Mousepad, Transmission...) get the Lunaria colours, the same window
  rim and pill of window buttons as the other windows, round fields, switches,
  menus and tabs, DM Sans and the Lunaria icons, in light and in dark. In the
  settings of libadwaita apps each row is its own card. Open GTK 3 and libadwaita apps
  follow a switch between light and dark; the other GTK 4 apps do when they are
  started again. `--no-gtk` leaves them as they were.
- **Flatpak apps too.** When Flatpak is installed, its apps are allowed to read
  (not to change) the GTK theme and settings: `~/.themes`,
  `~/.config/gtk-3.0` and `~/.config/gtk-4.0`. `--no-flatpak` skips this.
- **Firefox theme, optional.** `./install.sh --firefox` rounds the tabs, address
  bar and menus of Firefox and gives it the Lunaria window buttons and accent.
  Off by default, since an update of Firefox can break part of it. Updates of
  Lunaria keep it.
- Uninstalling puts back your GTK theme and your own `gtk.css`, `userChrome.css`
  and Flatpak permissions. If `~/.config/gtk-4.0/gtk.css` was a symbolic link, it
  comes back as a regular file with the same rules.

### For developers
- `tools/lunaria/gtk.py` writes `gtk/` and `firefox/` from the tokens and the
  styles of `tools/templates/gtk/`.
- The test session has a desktop portal and restarts kded at login, so the dark
  mode of libadwaita can be tested. `testenv.sh shot NAME PREFIX gtk` takes
  pictures of the GTK apps.

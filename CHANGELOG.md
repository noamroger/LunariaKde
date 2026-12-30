# Changelog

Every release of Lunaria is listed here. The release workflow copies the
section of the version being published into the GitHub release notes, so
each new version needs its own `## X.Y.Z` section before VERSION is bumped
on `main` (CI checks it).

## 1.8.5

Five visible defects of 1.8.4, fixed in light and dark mode.

### Fixed
- **Windows had square bottom corners and no rim.** `install.sh` asked KWin
  for windows without borders, so the Aurorae decoration only drew the title
  bar. Windows now get the whole frame: 18 px corners all around and the thin
  light rim. Maximized windows still fill the screen without any border.
- **White text on a light background** in light mode: the active tab of Kate,
  the "Browse" button of Gwenview, checked and pressed buttons, open menu bar
  entries and pressed list headers are now written in dark.
- **Dark text on bright blue** in the sidebar of Dolphin and of the file
  dialog (light mode). KDE writes the selected place in the normal text colour
  while the sidebar does not have the keyboard focus: the selection is now
  pale blue in that case, and stays bright blue with white text in the list
  that has the focus.
- **`todo.txt` showed a page marked "CHANGELOG"** from the WhiteSur icon
  pack: that file name has a type of its own (`text/x-todo-txt`), which
  Lunaria did not draw. It now has the Lunaria page, and so do 40 other kinds
  of notes and source files (reStructuredText, Org, Scala, Sass, Verilog…).
- **System Settings showed the Breeze desktop** as the picture of both Lunaria
  global themes. They now have their own previews (desktop, lock screen and
  loading screen).

### For developers
- `tools/check-contrast.py` measures the contrast of the text of every widget
  of the Kvantum styles in each state; CI runs it.

### How to get it
- Run the one-line installer again (or `./install.sh` from the archive), then
  restart the open apps.

## 1.8.4

### Fixed
- **A huge virtual keyboard covered the login screen** as soon as you clicked
  the password field (seen on Debian 13). SDDM loads Qt's on-screen keyboard
  by default (`InputMethod=qtvirtualkeyboard`) whenever the
  `qml6-module-qtquick-virtualkeyboard` package is installed, and it opens
  each time a text field gets focus, hiding the clock, the user row and the
  field itself. `install.sh` now writes `/etc/sddm.conf.d/lunaria.conf` with
  an empty `InputMethod=`, so the login screen never shows it. The file is
  read after KDE's `kde_settings.conf`, so it wins over the SDDM default, and
  it is only written when the Lunaria login screen is installed (not with
  `--no-sddm`).
- `uninstall.sh` removes `/etc/sddm.conf.d/lunaria.conf` along with the
  Lunaria login screen, which brings back SDDM's default behaviour.

### How to get it
- Run the one-line installer again (or `./install.sh` from the archive);
  `sudo` asks for your password to update the login screen. SDDM reads its
  settings when it starts, so the keyboard is gone after the next reboot
  (or after `sudo systemctl restart sddm`, which closes your session).

## 1.8.3

### Fixed
- **The bar kept Plasma's own system tray icons** (clipboard, Bluetooth,
  battery, brightness, network, volume…) next to the Lunaria status pill on
  Plasma 6.0 to 6.4, which Debian 13 ships (Plasma 6.3). On those versions
  the system tray keeps its settings in a containment of its own, named by
  the widget's `SystrayContainmentId`, and the layout wrote the list of hidden
  icons to the widget itself, where Plasma never reads it. The layout now
  finds the tray's own containment when there is one (Plasma 6.5 and later
  keep the settings in the widget, which still works).
- Reinstalling now also fixes bars set up by Lunaria 1.8.2 and older, and
  bars kept with `--keep-layout`: `install.sh` hides the same icons live in
  every Lunaria bar's system tray.

### Changed
- The tray also hides the Caps Lock indicator (`keyboardindicator`) and the
  printer queue (`printmanager`). The system widgets stay loaded, hidden, so
  volume keys and notification popups keep working, and app icons (Discord,
  Steam…) still show in the tray. Hidden widgets stay one click away under
  the small arrow.

## 1.8.2

### Fixed
- **The one-line install failed on most distributions** with
  `curl: (3) URL rejected: Malformed input to a URL function` and
  `Download failed: .../releases/download/13 (trixie)/lunaria-kde.tar.gz`.
  `get.sh` loaded `/etc/os-release` to detect the distribution, and that file
  sets its own `VERSION` variable (`13 (trixie)` on Debian 13, `24.04 LTS`
  on Ubuntu, `43 (KDE Plasma Desktop Edition)` on Fedora…), which replaced
  the release to download. `get.sh` now reads `/etc/os-release` in a
  separate shell and only keeps the distribution name and family, and the
  release tag lives in its own `RELEASE_TAG` variable. Every distribution
  whose `os-release` has a `VERSION` line was affected (Arch was not).

### Changed
- `get.sh --version` now checks the tag before using it in the download
  address: `1.8.2` is accepted and turned into `v1.8.2`, anything that is not
  a release tag (spaces, slashes…) stops with a clear message instead of a
  broken download.

## 1.8.1

### Fixed
- **Wrong icons outside of files** with the Lunaria icon theme. When KDE
  does not find an icon, it tries shorter names inside the same theme first
  (`audio-volume-high` → `audio` → `audio-x-generic`), so Lunaria drawings
  showed up in the wrong places: the music file page on the volume popup and
  on the "playing audio" badge of taskbar apps, the screen icon on the power
  buttons (`system-shutdown`, `system-log-out`), the big folder on "New
  folder" buttons, the gear on every System Settings page, the weather app
  on weather states, the info disc on every dialog. The installer now links
  the exact status, action and other icons of WhiteSur (or Papirus) and
  Breeze into the Lunaria theme, so KDE finds them first, and the Lunaria
  drawings only answer for the apps, folders, devices and file types they
  were made for. Generic aliases such as `settings`, `system`, `help-about`
  or `dialog-information` were removed.
- **Monochrome icons follow the colours again**: the theme now tells KDE to
  recolour symbolic icons, so bar, tray and menu symbols are light on the
  dark bar and in dark mode.

### Added
- **Lunaria volume, microphone and brightness icons** for the bar, the
  taskbar badges and the on-screen popups: a rounded speaker with one to
  three waves or a cross (muted), a microphone with its level, a sun with
  longer rays as the brightness grows. They follow the colour scheme.

## 1.8.0

### Added
- **Lunaria loading screen**: the KDE splash shown while the desktop starts
  is replaced by a Lunaria one, in light and dark. A glowing blue orb with
  the crescent and star rises in on a pale sky (deep navy in dark mode), the
  star twinkles, a thin blue pill shows the progress, and everything fades
  into the desktop.
- **Lunaria icon theme**: original glossy, free-form icons for the default
  apps (Files, Terminal, Settings, Calculator, Clock, Music, Photos, Notes,
  Text editor, Code editor, Weather, Browser, Mail, Calendar, Software store,
  Archives, System monitor, Document viewer, Screenshot, Video, Camera,
  Contacts, Help, Info center, Night light, KDE Connect, Disks), blue folders
  with an engraved emblem (Home, Desktop, Documents, Downloads, Music,
  Pictures, Videos…), trash, drives and white document pages with a coloured
  badge for common file types. KDE, GNOME and Xfce app names all point to the
  same drawings. Every other icon falls back to WhiteSur, Papirus or Breeze.
  `install.sh --no-icons` keeps the previous icon pack.

### Fixed
- **Garbled download progress** in the one-line install: with `--dev`,
  GitHub sends the archive without its size and curl's progress bar turned
  into a bouncing `#=O=-` animation. `get.sh` now draws one clean line: a bar
  with the percentage when the size is known, the downloaded megabytes
  otherwise.

### Changed
- The global themes now set the Lunaria icons and loading screen;
  `uninstall.sh` puts Breeze back when they still point to Lunaria.
- Already on Lunaria? Run the one-line install again to get the new icons
  and loading screen, then log out and back in.

## 1.7.1

### Fixed
- **Install from a release failed on 1.7.0**: the release archive did not
  contain the new `konsole/` folder, so `install.sh` stopped when it copied
  the Konsole profile. The archive now ships every folder of the repository
  except the developer tools and docs, so a new folder can no longer be
  forgotten.

### Changed
- Release notes are now written by hand in `CHANGELOG.md` and published with
  each release. CI fails if VERSION has no matching section.

## 1.7.0

Matches the LunariaOS 2026 screenshots and videos, detail by detail.

### Taskbar
- New navy glass bar (`#0E1923` at 80 %) that gives its widgets the full bar
  height.
- New default launcher logo **sparkle** (a crescent with a four-point star).
  The other logos are still available with `set-logo.sh`.
- New **separator** widget (`org.lunaria.separator`): the thin white line
  between the logo and the apps.
- New app indicators: a short bar under the active app, a dot under other
  open apps, a dimmer dot for minimized apps and a bright dot for apps that
  ask for attention. Hovered apps get a rounded glass tile.
- Activity Bar redesigned: music pill, **Do not disturb** pill (click to turn
  it off) and a status pill with network, Bluetooth, volume and battery.
- Clock with a fixed medium-weight font.
- New **notifications** widget (`org.lunaria.notifications`): a ring with the
  number of unread notifications. It opens a notification center with
  **Do not disturb** and **Clear all** buttons and rounded notification rows.
- System tray icons that the Activity Bar already shows are hidden.

### Windows and colors
- New light palette (window `#F5F8FB`, accent `#4781FF`) and dark palette
  (window `#0C0E11`, views `#17191D`, accent `#2F8CFF`).
- Window corners are rounder (18 px) and have a thin bright rim.
- Title bar buttons are grouped in a single pill (minimize, maximize, close)
  with round hover highlights. The restore button shows two stacked squares.
- Windows are almost opaque (apps 93 %, title bars 97 %) with the desktop
  blurred behind them.
- Rounder selections in lists and grids in apps (Kvantum).
- Rounder popups (18 px) and tooltips (14 px).

### Launcher (Index)
- Logo centred and sized to the bar.
- Category pills: the selected one is white with dark text, the others are
  glass.

### Lock and login screens
- New default clock style **bold**: a large, heavy clock at the top.
- Music card under the clock, tinted with the colors of the album cover, with
  a large cover, seek bar, playback controls and an album pill.
- User row with a large avatar and name, and a wide glass password field with
  a button to show the password.
- The SDDM login screen uses the same clock, user row and password field.

### Terminal
- New **Konsole** profile and color scheme (Lunaria): dark navy, translucent
  and blurred, JetBrains Mono, with comfortable margins. It is set as the
  default profile and removed again by `uninstall.sh`.

### Wallpapers
- Two new original wallpapers, **Arc** (light) and **Arc Night** (dark). They
  are the new defaults for the desktop and the lock screen.

### Install
- `get.sh` works for a user who has no `~/.local/share` folder yet.
- The DM Sans font is downloaded from `raw.githubusercontent.com`.
- The dark version falls back to the WhiteSur icons when WhiteSur-dark is
  missing.

## 1.6.0
- New **Lunaria Weather** widget (Open-Meteo): current conditions, hourly and
  daily forecasts in the LunariaOS style.

## 1.5.2
- The power button of the Index launcher opens a menu: Sleep, Log out, Shut
  down.

## 1.5.1
- Super opens the Index launcher and Alt+Space opens KRunner.

## 1.5.0
- Index launcher, Lunaria lock screen and SDDM login screen,
  `set-clock-style.sh`, see-through windows, centred KRunner.

## 1.4.0
- Player card inside a glass frame with a rim, optically centred logos,
  shuffle, repeat and volume in the player.

## 1.3.0
- Activity Bar widget, frosted-glass open and minimize effects, logos and
  `set-logo.sh`, pinned apps kept across reinstalls.

## 1.1.0
- One-line install with an Install / Uninstall menu.

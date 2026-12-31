# Lunaria for KDE Plasma 6

> [!IMPORTANT]
> **This is not LunariaOS, and it is not made by its team.** It is an unofficial, personal project. It is not affiliated with, endorsed by or supported by LunariaOS or the Dimension Team.
>
> **It is made with AI.** The code, the drawings and the texts are written by an AI, directed by one person. Expect rough edges.
>
> **What it is for:** enjoying a similar look on KDE Plasma while waiting for the official release of LunariaOS. It is a theme based on what their public videos show, not a preview of the real system, which will be its own thing. When it comes out, use the original.
>
> Please do not report problems with this theme to the LunariaOS team: [open an issue here](https://github.com/noamroger/LunariaKde/issues) instead.

An all-in-one theme that brings the LunariaOS look (as shown in the videos on its website) to any Linux distribution running KDE Plasma 6. Colors, shapes, layout and animations are matched to the LunariaOS presentation videos. The wallpapers, launcher icon, window decorations and effects are original work: no LunariaOS logo or wallpaper is copied.

![Lunaria light: Dolphin and the music player of the Activity Bar](docs/preview.png)

![Lunaria dark: Index launcher and the Lunaria Konsole profile](docs/preview-dark.png)

![Lock screen: bold clock and music card tinted with the album colors](docs/preview-lock.png)

![Notification center with Do not disturb](docs/preview-notifications.png)

![Window animations](docs/animations.gif)

> Captured on Lunaria 1.7.1 in a headless Plasma 6.6 test session. The track in the player is a test track.

## Install in one line

```bash
curl -fsSL https://raw.githubusercontent.com/noamroger/LunariaKde/main/get.sh | bash
```

A menu opens:

```
  ◐  Lunaria for KDE Plasma 6
     Source: latest release

  1) Install (light)
  2) Install (dark)
  3) Uninstall
  4) Quit
```

When the installation is done, **log out and log back in**.

The command detects your distribution (Debian/Ubuntu, Fedora, Arch, openSUSE), installs what is missing, downloads the [latest release](https://github.com/noamroger/LunariaKde/releases/latest) (built from the `main` branch) and runs the installer. `sudo` asks for your password for the packages. Do not run the command as root.

### Options

Add options after `bash -s --` to skip the menu or choose what to install, for example:

```bash
# dark version, straight away
curl -fsSL https://raw.githubusercontent.com/noamroger/LunariaKde/main/get.sh | bash -s -- --install --dark

# current state of the dev branch (may be unstable)
curl -fsSL https://raw.githubusercontent.com/noamroger/LunariaKde/main/get.sh | bash -s -- --dev
```

| Option | Effect |
|---|---|
| `--install` | install without the menu |
| `--uninstall` | uninstall without the menu |
| `--dark` | dark version |
| `--dev` | install the current `dev` branch instead of the latest release |
| `--version v1.2.0` | install a specific release |
| `--no-packages` | do not install any package (no `sudo`) |
| `--no-download` | do not download icons, cursor, font or widget |
| `--keep-layout` | keep your current panels |
| `--logo NAME` | launcher logo: `sparkle` (default), `orbit`, `crescent`, `halo`, `classic`, or a path to your own `.svg`/`.png` |
| `--no-sddm` | keep your login screen (the Lunaria one is installed system-wide with `sudo`) |
| `--no-icons` | keep the WhiteSur (or Papirus) icons instead of the Lunaria icon set |

`--dev` and `--version` also work with the menu: `... | bash -s -- --dev` opens the menu with "Source: dev branch".

Before changing anything, your settings are backed up to `~/.config/lunaria-backup-<date>/`.

Your pinned taskbar apps are kept when you reinstall or update Lunaria, and also across an uninstall followed by a new install.

### Change the launcher logo

Pick one of the built-in logos, or use your own image (SVG or PNG), at any time:

```bash
~/.local/share/lunaria-kde/set-logo.sh crescent
~/.local/share/lunaria-kde/set-logo.sh ~/Pictures/my-logo.svg
```

Plasma restarts on its own so the new logo shows right away. Running the script without an argument lists the built-in logos. You can also choose it at install time with `--logo`.

### Change the clock of the lock and login screens

```bash
~/.local/share/lunaria-kde/set-clock-style.sh stacked
```

Styles: `bold` (a huge, heavy time, default), `classic` (date above the time), `inverted` (time above the date), `stacked` (hours over minutes), `text` (the time in words, "three ten") and `one` (a short date above the time). `sudo` asks for your password to change the login screen too; add `--no-sddm` to change only the lock screen. Your choice is kept when you reinstall.

### Requirements

- **KDE Plasma 6** on Debian 13 "Trixie", Ubuntu/Kubuntu 24.10+, Fedora KDE, Arch, openSUSE Tumbleweed…
  - Debian/Ubuntu: `sudo apt install kde-plasma-desktop`
  - Fedora: `sudo dnf install @kde-desktop-environment`
  - Arch: `sudo pacman -S plasma-meta`
- A running Plasma session, preferably **Wayland** (smoother blur and animations).
- The Lunaria login screen needs **SDDM** (the usual KDE login manager), version 0.21 or later with Qt 6. The installer also turns off SDDM's on-screen keyboard (`InputMethod=` in `/etc/sddm.conf.d/lunaria.conf`), which otherwise pops up over the login screen as soon as you click the password field.
- The installer adds these packages: the **Aurorae** decoration engine (`kwin-style-aurorae` on Debian/Ubuntu, `aurorae` elsewhere, a separate package since Plasma 6.3), **Kvantum**, the Inter and JetBrains Mono fonts, and `git`/`curl`.

### Manual install

1. Download `lunaria-kde.tar.gz` from the [latest release](https://github.com/noamroger/LunariaKde/releases/latest).
2. `tar -xzf lunaria-kde.tar.gz && cd lunaria-kde`
3. `./install.sh` (or `./install.sh --dark`)

## What you get

| In the LunariaOS videos | In this theme |
|---|---|
| Bright, almost white apps, very rounded corners, large soft shadows | **Lunaria** color scheme (`#F5F8FB` windows, white cards), **KvLunaria** Kvantum app style (rounded flat controls, selected items filled with the accent) and **Lunaria** window decoration: 18 px radius, a white rim, 28 px diffuse shadow, rounded bottom corners |
| Dark mode: near-black windows with a light rim | **Lunaria Dark**: `#0C0E11` windows, `#17191D` cards, a light 2 px rim around each window |
| Vivid blue accent | `#4781FF` (`#2F8CFF` in dark mode) everywhere: selections, buttons, links, focus |
| Window buttons grouped in one pill: dash, two overlapping squares, cross | Same: minimize, maximize and close share one white pill (dark grey in dark mode), a round highlight on hover, red for close |
| One floating bar at the bottom, almost black navy glass | **lunaria** Plasma style (`#0E1923` at 80 %, strong blur, 16 px radius); popups in a lighter glass |
| Bar: crescent logo, a short line, apps on the left (a short bar under the app in use, a dot under the other open apps, no tile); pills, date and time and a notification counter on the right | Layout installed as is: Lunaria Index (crescent and star logo), **Lunaria Separator**, task manager with the Lunaria indicators, system tray (app icons), Activity Bar pills, "Sat 21 22:57" clock, **Lunaria Notifications** ring. The logo keeps its place whether the bar floats or touches a maximized window |
| Activity Bar: a music pill (cover and title), a "Do not disturb" pill and a status pill (wifi, Bluetooth, volume, battery); the music pill opens a glass player tinted with the cover's colors | **Lunaria Activity Bar** widget (included): same pills (the "Do not disturb" one shows while notifications are silenced; click it to turn it off), a player card tinted with the album color (draggable seek bar, shuffle, previous/play/next, repeat all/one, volume; click the cover to open the player app), and a status card with shortcuts to the network, Bluetooth, sound and battery settings |
| Index launcher: "Search anything", category pills, app grid, user bar | **Lunaria Index** widget (included): search field, category pills, 5-column app grid (or a list), user with a power menu (Sleep, Log out, Shut down), files and view buttons. Search uses the KRunner plugins (apps, settings, files, calculator…) |
| Shortcuts | `Super` (Windows key) alone opens the Index launcher, `Alt+Space` opens KRunner (centered, same style). Each key opens one thing only |
| Weather app: city list with local times, live sky with the current conditions, daily and hourly forecast, sunrise and sunset | **Lunaria Weather** widget (included, add it from *Add Widgets*): the same layout on the desktop, or a temperature in the bar that opens it. Sky drawn live for the weather and time of day (clouds, sun rays, rain, snow, stars), colour weather icons, Standby clock, search to add cities. Data from [Open-Meteo](https://open-meteo.com) (free, no account or key). Follows the light or dark color scheme |
| Lock screen: a huge bold clock, the music playing in a glass card tinted with the album colors and an album pill, the user picture and name side by side, a wide glass password field with an eye | **Lunaria** lock screen: the same (seek bar and previous/play/next work), the user and the field appear when you touch the mouse or keyboard. The **Lunaria** SDDM login screen has the same clock, user row and field, plus round corner buttons |
| Notification counter and notification center | **Lunaria Notifications** widget: a ring with the number of unread notifications (hidden when there are none) that opens a glass list with "Do not disturb" and "Clear all" |
| Terminal: dark see-through glass | **Lunaria** Konsole profile (dark navy, 82 % opaque, blurred) set as the default |
| Clock styles (Customization app) | Bold, Classic, Inverted, Stacked, Text and One with `set-clock-style.sh` |
| Launcher and notifications in dark glass | Same slate glass for every popup, with glass search fields and rounded highlights |
| You can see what is behind windows | Apps are 93 % and title bars 97 % opaque with the desktop blurred behind them. Video players, image and document viewers, editors and creative apps stay opaque |
| Bold animations with real frosted glass | **Lunaria Open** effect: the window rises from below as a blurred, milky, see-through glass pane and the glass clears with a bounce. **Lunaria Minimize** effect: the window frosts over and dives into its taskbar icon, then springs back. Popups of the Activity Bar fade in from blurred to sharp. Desktops slide, popups fade |
| Start animation: a glowing blue orb on a pale sky while the desktop loads | **Lunaria loading screen** (KSplash, light and dark): the orb with the crescent and star rises in, the star twinkles, a thin blue progress pill fills up, then everything fades into the desktop |
| Colorful glossy icons | **Lunaria icons**: original free-form glossy icons for the default apps (files, terminal, settings, calculator, clock, music, photos, notes, weather, browser, mail, calendar, store, video, camera…), blue folders with an engraved emblem, white document pages with a coloured badge. Monochrome volume, microphone and brightness icons for the bar and the on-screen popups. Every other icon (brand logos, toolbar, status and menu icons) keeps the look of WhiteSur, Papirus or Breeze: the installer links them into the theme by their exact names |
| Rounded white cursor with a black outline | **Bibata Modern Ice** |
| Rounded geometric font | **DM Sans** (Inter as fallback) |
| Day and night wallpapers, a huge glowing blue disc | Original **Arc** and **Arc Night** (default, also on the lock and login screens), **Halo**, **Halo Night**, **Clouds**, **Clouds Night** and **Glass** wallpapers (4K) |
| Index (file search) | Type in Index (`Super`) or in KRunner (`Alt+Space`) |
| Multitasking | `Meta+W` opens the Overview |
| Automatic light/dark | Lunaria during the day, Lunaria Dark at night (Plasma 6.5+) |

## Finishing touches (5 minutes, optional)

1. **Wallpaper**: right-click the desktop › *Configure Desktop* › pick **Lunaria Arc**, **Lunaria Halo**, **Lunaria Clouds**, **Lunaria Glass** or a Night version.
2. **Effect timings**: *System Settings › Window Management › Desktop Effects* lists **Lunaria window open/close** and **Lunaria minimize**.

## Known limits

- **App content** (Dolphin, System Settings…) keeps the structure of KDE apps. The theme changes colors, roundness, fonts and animations, not the window layouts shown in the LunariaOS mockups.
- **Lock screen**: Plasma 6 reads the lock screen from its shell package. A script run at each login (`~/.config/plasma-workspace/env/lunaria-shell.sh`) copies that package into `~/.local/share/plasma/shells/` with the Lunaria lock screen in it, so it follows Plasma updates at the next login. Uninstalling removes the copy.
- **Launcher**: the category pills are the menu categories of your distribution (Development, Games, Graphics…), not the LunariaOS ones ("Productivity", "Developing"…).
- **Translucent windows** need Kvantum and a compositor with blur. Apps that draw their own background (Firefox, Electron apps) stay opaque.
- **Animations** need a working GPU compositor. On a virtual machine without 3D acceleration KWin turns them off. Without OpenGL shaders, the windows still zoom and fade but without the frosted glass.
- **Activity Bar**: there is no "like" button, because players (Spotify included) do not share that action with the desktop on Linux. The timer pill and the "Connected to phone" pill of the videos are not reproduced yet. The network part needs Plasma's network applet (`plasma-nm`, installed with Plasma on most distributions).

## Uninstall

Run the install command again and choose **3) Uninstall**, or directly:

```bash
curl -fsSL https://raw.githubusercontent.com/noamroger/LunariaKde/main/get.sh | bash -s -- --uninstall
```

If you installed by hand, run `./uninstall.sh` from the archive folder. Uninstalling restores your last backup, switches the effects back to the KDE defaults, puts back your previous login screen (with `sudo`) and the stock lock screen, and removes the Lunaria files. Log out afterwards. The Lunaria icons and loading screen are removed, the WhiteSur icons, Bibata cursor and DM Sans font stay installed, since other themes can use them.

## Repository layout

```
get.sh                          one-line install / uninstall menu
install.sh / uninstall.sh       install and roll back: run the modules of install.d/
install.d/NN-name.sh            one part of the theme each: files, settings, removal (see its README)
shell/                          changes to Plasma's shell package, applied at each login
color-schemes/                  LunariaLight.colors, LunariaDark.colors
desktoptheme/lunaria/           Plasma style: bar, popups, tooltips in slate glass
aurorae/Lunaria, LunariaDark/   light and dark window decorations
kvantum/KvLunaria, ...Dark/     app style (based on KvLibadwaita)
kwin-effects/lunaria_*/         window open/close and minimize animations (+ frosted glass shader)
plasmoids/org.lunaria.activitybar/  Activity Bar widget (music and status pills)
plasmoids/org.lunaria.index/    Index launcher (Super key)
plasmoids/org.lunaria.weather/  Weather widget (Open-Meteo)
plasmoids/org.lunaria.edgespacer/   keeps the logo in place when the bar docks
plasmoids/org.lunaria.separator/    short line after the logo
plasmoids/org.lunaria.notifications/  notification ring and notification center
konsole/                        Lunaria terminal profile and colors
lockscreen/                     lock screen (installed through the shell package)
sddm/lunaria/                   SDDM login screen (Clock.qml shared with lockscreen/)
set-logo.sh                     change the launcher logo
set-clock-style.sh              change the clock of the lock and login screens
look-and-feel/org.lunaria.*     light and dark global themes + bar layout
wallpapers/Lunaria*/            4K wallpapers
icons/logos/                    built-in launcher logos (sparkle, orbit, crescent, halo, classic)
icon-theme/Lunaria/             Lunaria icon theme (generated by tools/icons.py)
look-and-feel/*/contents/splash/  loading screen (generated by tools/splash.py + tools/render-splash.sh)
look-and-feel/*/contents/previews/  pictures shown in System Settings > Global Theme
*/lunaria/                      copies of the shared QML kit (generated, do not edit)
changes/                        release notes in progress, one file per branch
tools/generate.py               regenerates everything from the design tokens
tools/lunaria/tokens.py         the design tokens: colors, opacities, radii, spacings, durations
tools/lunaria/*.py              one generator per part of the theme
tools/qml/                      shared QML kit: glass card, pill, round button, slider, switch
tools/layout.d/                 the bar layout of both global themes, one file per part
tools/testenv/                  Plasma test session in Docker, pictures and comparisons
tools/changelog.py              joins changes/ into CHANGELOG.md for a release
tools/render-wallpapers.sh      renders tools/wallpaper-src/*.svg to 4K PNG
tools/icons.py                  draws the Lunaria icons and links every app / file type name to them
tools/splash.py, render-splash.sh  loading screen QML and pictures
tools/check-contrast.py         checks that the Kvantum text colours are readable (run by CI)
docs/                           screenshots, FEATURES.md (every LunariaOS feature and its status)
```

## Development

- `main` = production. Every push to `main` runs the checks, then, if the number in `VERSION` is new, publishes the `vX.Y.Z` release with the `lunaria-kde.tar.gz` archive. The one-line install uses that release.
- `dev` = work in progress. The checks (CI) run on every push, and `get.sh --dev` installs it.
- To ship a version: work on `dev`, bump `VERSION`, run `tools/changelog.py X.Y.Z` to turn `changes/` into its section of `CHANGELOG.md` (it becomes the release notes), then merge `dev` into `main`.
- Colors and shapes live in `tools/lunaria/tokens.py`, the drawings in the generators next to it. After a change, run `python3 tools/generate.py` and commit the generated files (CI checks they are up to date). Wallpaper PNGs are rendered with `tools/render-wallpapers.sh` (needs Node and Playwright).

## Credits

- KvLunaria is a recolor of [KvLibadwaita](https://github.com/GabePoel/KvLibadwaita) by GabePoel (GPL-3.0, see `kvantum/LICENSE-KvLibadwaita`).
- Downloaded at install time: [WhiteSur icons](https://github.com/vinceliuice/WhiteSur-icon-theme), [Bibata cursor](https://github.com/ful1e5/Bibata_Cursor), [DM Sans](https://fonts.google.com/specimen/DM+Sans), [Plasmusic Toolbar](https://github.com/ccatterina/plasmusic-toolbar) (fallback music widget).

This theme is not affiliated with LunariaOS or the Dimension Team.

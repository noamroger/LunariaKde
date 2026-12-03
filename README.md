# Lunaria for KDE Plasma 6

An all-in-one theme that brings the LunariaOS look (as shown in the videos on its website) to any Linux distribution running KDE Plasma 6. Colors, shapes, layout and animations are matched to the LunariaOS presentation videos. The wallpapers, launcher icon, window decorations and effects are original work: no LunariaOS logo or wallpaper is copied.

![Lunaria on Plasma 6.6](docs/preview.png)

![Launcher in slate glass](docs/preview-launcher.png)

![Window animations](docs/animations.gif)

> These captures come from a headless Plasma 6.6 test session, without the WhiteSur icon pack (hence the "?" icons in the taskbar). On a real install the icons, cursor and font are downloaded too.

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
| `--logo NAME` | launcher logo: `orbit` (default), `crescent`, `halo`, `classic`, or a path to your own `.svg`/`.png` |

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

### Requirements

- **KDE Plasma 6** on Debian 13 "Trixie", Ubuntu/Kubuntu 24.10+, Fedora KDE, Arch, openSUSE Tumbleweed…
  - Debian/Ubuntu: `sudo apt install kde-plasma-desktop`
  - Fedora: `sudo dnf install @kde-desktop-environment`
  - Arch: `sudo pacman -S plasma-meta`
- A running Plasma session, preferably **Wayland** (smoother blur and animations).
- The installer adds these packages: the **Aurorae** decoration engine (`kwin-style-aurorae` on Debian/Ubuntu, `aurorae` elsewhere, a separate package since Plasma 6.3), **Kvantum**, the Inter and JetBrains Mono fonts, and `git`/`curl`.

### Manual install

1. Download `lunaria-kde.tar.gz` from the [latest release](https://github.com/noamroger/LunariaKde/releases/latest).
2. `tar -xzf lunaria-kde.tar.gz && cd lunaria-kde`
3. `./install.sh` (or `./install.sh --dark`)

## What you get

| In the LunariaOS videos | In this theme |
|---|---|
| Bright, almost white apps, very rounded corners, large soft shadows | **Lunaria** color scheme (`#F4F7FB` / white), **KvLunaria** Kvantum app style (rounded flat controls) and **Lunaria** window decoration: 14 px radius, 28 px diffuse shadow, rounded bottom corners |
| Vivid blue accent | `#2F7BF5` everywhere (selections, buttons, links, focus) |
| Window buttons: dash, filled rounded square, cross, in black | Same glyphs, monochrome, grey pill on hover, red for close |
| One floating bar at the bottom, dark slate glass | **lunaria** Plasma style (`#2F3749` at 80 %, strong blur, 16 px radius) |
| Bar: logo, separator, apps on the left; music, tray, date and time on the right | Layout installed as is (launcher, separator, pinned apps, spacer, Activity Bar pills, system tray, "Thu 3 13:23" clock) |
| Activity Bar: a music pill (cover and title) and a wifi/battery pill; the music pill opens a glass player tinted with the cover's colors | **Lunaria Activity Bar** widget (included): same pills, a player card tinted with the album color (draggable seek bar, shuffle, previous/play/next, repeat all/one, volume; click the cover to open the player app), and a status card with shortcuts to the network, Bluetooth, sound and battery settings |
| Launcher and notifications in dark glass | Same slate glass for every popup |
| Bold animations with real frosted glass | **Lunaria Open** effect: the window rises from below as a blurred, milky, see-through glass pane and the glass clears with a bounce. **Lunaria Minimize** effect: the window frosts over and dives into its taskbar icon, then springs back. Popups of the Activity Bar fade in from blurred to sharp. Desktops slide, popups fade |
| Colorful glossy icons | **WhiteSur** icon pack (the closest match), Papirus as fallback |
| Rounded white cursor with a black outline | **Bibata Modern Ice** |
| Rounded geometric font | **DM Sans** (Inter as fallback) |
| Day and night wallpapers | Original **Halo**, **Halo Night**, **Clouds**, **Clouds Night** and **Glass** wallpapers (4K) |
| Index (file search) | KRunner: `Alt+Space`, or type in the launcher |
| One-key multitasking | Press `Super` alone → Overview |
| Automatic light/dark | Lunaria during the day, Lunaria Dark at night (Plasma 6.5+) |

## Finishing touches (5 minutes, optional)

1. **Wallpaper**: right-click the desktop › *Configure Desktop* › pick **Lunaria Halo**, **Lunaria Clouds**, **Lunaria Glass** or a Night version.
2. **Effect timings**: *System Settings › Window Management › Desktop Effects* lists **Lunaria window open/close** and **Lunaria minimize**.

## Known limits

- **App content** (Dolphin, System Settings…) keeps the structure of KDE apps. The theme changes colors, roundness, fonts and animations, not the window layouts shown in the LunariaOS mockups.
- **Lock screen**: it gets the Clouds wallpaper, but the clock stays centered (LunariaOS shows it at the top left).
- **Launcher**: Kickoff has no category pills ("Productivity", "Games"…). It has search, favorites and categories in a list.
- **Animations** need a working GPU compositor. On a virtual machine without 3D acceleration KWin turns them off. Without OpenGL shaders, the windows still zoom and fade but without the frosted glass.
- **Activity Bar**: there is no "like" button, because players (Spotify included) do not share that action with the desktop on Linux. The timer pill and the "Connected to phone" pill of the videos are not reproduced yet. The network part needs Plasma's network applet (`plasma-nm`, installed with Plasma on most distributions).

## Uninstall

Run the install command again and choose **3) Uninstall**, or directly:

```bash
curl -fsSL https://raw.githubusercontent.com/noamroger/LunariaKde/main/get.sh | bash -s -- --uninstall
```

If you installed by hand, run `./uninstall.sh` from the archive folder. Uninstalling restores your last backup, switches the effects back to the KDE defaults and removes the Lunaria files. Log out afterwards. The WhiteSur icons, Bibata cursor and DM Sans font stay installed, since other themes can use them.

## Repository layout

```
get.sh                          one-line install / uninstall menu
install.sh / uninstall.sh       install and roll back
color-schemes/                  LunariaLight.colors, LunariaDark.colors
desktoptheme/lunaria/           Plasma style: bar, popups, tooltips in slate glass
aurorae/Lunaria, LunariaDark/   light and dark window decorations
kvantum/KvLunaria, ...Dark/     app style (based on KvLibadwaita)
kwin-effects/lunaria_*/         window open/close and minimize animations (+ frosted glass shader)
plasmoids/org.lunaria.activitybar/  Activity Bar widget (music and status pills)
set-logo.sh                     change the launcher logo
look-and-feel/org.lunaria.*     light and dark global themes + bar layout
wallpapers/Lunaria*/            4K wallpapers
icons/logos/                    built-in launcher logos (orbit, crescent, halo, classic)
tools/generate.py               regenerates everything from the palette (colors at the top of the file)
tools/render-wallpapers.sh      renders tools/wallpaper-src/*.svg to 4K PNG
docs/                           screenshots
```

## Development

- `main` = production. Every push to `main` runs the checks, then, if the number in `VERSION` is new, publishes the `vX.Y.Z` release with the `lunaria-kde.tar.gz` archive. The one-line install uses that release.
- `dev` = work in progress. The checks (CI) run on every push, and `get.sh --dev` installs it.
- To ship a version: work on `dev`, bump `VERSION`, then merge `dev` into `main`.
- Colors, decorations and wallpaper sources live in `tools/generate.py`. After a change, run `python3 tools/generate.py` and commit the generated files (CI checks they are up to date). Wallpaper PNGs are rendered with `tools/render-wallpapers.sh` (needs Node and Playwright).

## Credits

- KvLunaria is a recolor of [KvLibadwaita](https://github.com/GabePoel/KvLibadwaita) by GabePoel (GPL-3.0, see `kvantum/LICENSE-KvLibadwaita`).
- Downloaded at install time: [WhiteSur icons](https://github.com/vinceliuice/WhiteSur-icon-theme), [Bibata cursor](https://github.com/ful1e5/Bibata_Cursor), [DM Sans](https://fonts.google.com/specimen/DM+Sans), [Plasmusic Toolbar](https://github.com/ccatterina/plasmusic-toolbar) (fallback music widget).

This theme is not affiliated with LunariaOS or the Dimension Team.

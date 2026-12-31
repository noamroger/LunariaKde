# Lunaria for KDE Plasma 6

An all-in-one theme that brings the look of LunariaOS, as shown in the videos on its website, to any Linux distribution with KDE Plasma 6. It covers the whole desktop: windows, KDE and GTK apps, bar, launcher, notifications, control center, lock and login screens, icons, wallpapers and animations. Everything is original work: no logo, wallpaper or code of LunariaOS is copied.

![Lunaria light: files and the music player of the bar](docs/preview.png)

![Lunaria dark: the control center](docs/preview-dark.png)

| | |
|---|---|
| ![Index, the launcher](docs/preview-launcher.png) | ![Clock panel: calendar, weather, timer](docs/preview-clock.png) |
| ![Alt+Tab](docs/preview-alttab.png) | ![Lunaria Settings](docs/preview-settings.png) |
| ![Notification center](docs/preview-notifications.png) | ![Lock screen](docs/preview-lock.png) |

![Window animations](docs/animations.gif)

> Captured on Lunaria 2.0 in a Plasma 6.6 test session. The hardware, the track and the weather are simulated, and the animations are slowed down.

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

When Lunaria is already there, the menu starts with **u) Update**, which keeps your version, your options and everything you chose in Lunaria Settings.

When the installation is done, **log out and log back in**.

The command detects your distribution (Debian/Ubuntu, Fedora, Arch, openSUSE), installs what is missing, downloads the [latest release](https://github.com/noamroger/LunariaKde/releases/latest) (built from the `main` branch) and runs the installer. `sudo` asks for your password when a package is missing and for the login screen. Do not run the command as root.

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
| `--install`, `--uninstall` | install or uninstall without the menu |
| `--light`, `--dark` | light or dark version |
| `--dev` | the current `dev` branch instead of the latest release |
| `--version v1.8.5` | a specific release |
| `--defaults` | forget the choices kept from the last installation |
| `--keep-layout` | keep your current panels |
| `--logo NAME` | launcher logo: `sparkle` (default), `orbit`, `crescent`, `halo`, `classic`, or a path to your own `.svg`/`.png` |
| `--wallpaper NAME` | dynamic wallpaper: `arc` (default), `dunes`, `silk`, `halo` or `clouds` |
| `--screen-corners` | rounded corners on the screen |
| `--reduce-motion` | fades only: windows, menus and widgets do not move (`--full-motion` goes back) |
| `--firefox` | also theme Firefox (all its profiles) |
| `--union` | experimental, Plasma 6.8+: Union app style instead of Kvantum, with opaque windows |
| `--no-gtk` | leave the GTK apps as they are |
| `--no-flatpak` | do not let Flatpak apps read the GTK theme |
| `--no-app-layouts` | keep the toolbars and menus of the KDE apps as they are |
| `--no-notifications` | keep Plasma's notification popups and volume indicator |
| `--no-icons` | WhiteSur (or Papirus) icons instead of the Lunaria icon set |
| `--no-sddm` | keep your login screen (the Lunaria one is installed system-wide with `sudo`) |
| `--no-packages` | do not install any package |
| `--no-download` | do not download the cursor and the font |

An update remembers these options. To undo a `--no-…` one, use it without `no-`: `--gtk`, `--icons`, `--sddm`…

`--dev` and `--version` also work with the menu: `... | bash -s -- --dev` opens the menu with "Source: dev branch".

Before changing anything, your settings are backed up to `~/.config/lunaria-backup-<date>/`.

If an update fails (no connection, damaged download, window closed), the previous version comes back with your settings.

Your pinned taskbar apps are kept when you reinstall or update Lunaria, and also across an uninstall followed by a new install.

### Lunaria Settings

Open **Lunaria Settings** from the launcher, or *System Settings › Appearance & Style*, to change the theme without a terminal: light, dark or automatic, accent colour (eight, or your own), transparency, density, wallpaper, launcher logo, bar, animations, Alt+Tab, the clock of the lock screen, and updates.

The same choices exist as scripts in `~/.local/share/lunaria-kde/`:

```bash
./set-logo.sh crescent            # or ~/Pictures/my-logo.svg
./set-clock-style.sh stacked      # bold, classic, inverted, stacked, text, one
./set-motion.sh reduced           # or full
./settings/lunaria-settings.sh    # everything else: prints its commands
```

### Keyboard

| Keys | Action |
|---|---|
| `Super` | Index, the launcher |
| `Alt+Space` | KRunner |
| `Alt+Tab` | switch windows |
| `Meta+W` | Overview |
| `Meta+N` | "Do not disturb" on or off |

### Requirements

- **KDE Plasma 6** on Debian 13 "Trixie", Ubuntu/Kubuntu 24.10+, Fedora KDE, Arch, openSUSE Tumbleweed…
  - Debian/Ubuntu: `sudo apt install kde-plasma-desktop`
  - Fedora: `sudo dnf install @kde-desktop-environment`
  - Arch: `sudo pacman -S plasma-meta`
- A running Plasma session, preferably **Wayland** (smoother blur and animations).
- The Lunaria login screen needs **SDDM** (the usual KDE login manager), version 0.21 or later with Qt 6. The installer also turns off SDDM's on-screen keyboard (`InputMethod=` in `/etc/sddm.conf.d/lunaria.conf`), which otherwise pops up over the login screen as soon as you click the password field.
- The installer adds these packages: the **Aurorae** decoration engine (`kwin-style-aurorae` on Debian/Ubuntu, `aurorae` elsewhere, a separate package since Plasma 6.3), **Kvantum**, the Inter and JetBrains Mono fonts, and `git`/`curl`. Only the missing ones are installed.
- Optional: **KDE Connect** for the phone pill of the bar.

### Manual install

1. Download `lunaria-kde.tar.gz` from the [latest release](https://github.com/noamroger/LunariaKde/releases/latest).
2. `tar -xzf lunaria-kde.tar.gz && cd lunaria-kde`
3. `./install.sh` (or `./install.sh --dark`)

## What you get

**Windows and apps**
- **KDE and Qt apps** in a Kvantum style drawn for Lunaria: pill buttons, toolbars grouped in pills, rounded cards, a visible keyboard focus, text contrast of at least 4.5:1. Dolphin, Gwenview, Okular, Ark, Kate and Konsole have shorter toolbars.
- **GTK 3, GTK 4 and libadwaita apps**, Flatpak ones included, in the same colours, shapes and window buttons. **Firefox** on request (`--firefox`).
- **Window frame** with a translucent rim, 24 px corners, a soft shadow and one pill for the buttons. Apps and title bars let the blurred desktop through; video players, viewers and editors stay opaque.
- **Animations**: windows appear through frosted glass, dive into their icon, and glide to their new size. One set of durations everywhere, which follows the animation speed of System Settings.
- **Alt+Tab** with large live pictures, larger previews in the bar, and a small map of the desktops when you change desktop.

**Bar**
- **Index** (`Super`): favorites, recent apps, LunariaOS categories, search in apps, settings, files and more. KRunner (`Alt+Space`) has the same look.
- **Control center**: Wi-Fi, Bluetooth, "Do not disturb", dark mode, night light, power mode, volume per app, brightness per screen, battery, clipboard, background apps, and your phone with KDE Connect.
- **Music pill** that opens a player tinted with the colours of the album.
- **Clock panel**: calendar and events, weather, timer with its own pill, world clocks.
- **Notifications** in glass cards, with a center grouped by app and a timed "Do not disturb". Volume and brightness show in a small pill.
- **Weather** widget for the desktop or the bar, with a live sky. Data from [Open-Meteo](https://open-meteo.com), without an account; nothing is sent before you choose a city.

**Look**
- **Lunaria** and **Lunaria Dark**, switched by hand or with the day (Plasma 6.5+), eight accent colours or your own, three levels of transparency and three densities.
- **Icons**: glossy ones for the apps, bright folders, documents with a badge, and one set of rounded monochrome symbols for toolbars, menus and settings.
- **Dynamic wallpaper** that follows the real sunrise and sunset, in five original sets: Arc, Dunes, Silk, Halo and Clouds.
- **Loading, login, lock and logout screens** of one family, with six clock styles and the music on the lock screen.
- **Plasma's own widgets**, the widget explorer and the edit mode redrawn, DM Sans and the Bibata cursor.

**Languages**: English and French. German, Spanish, Italian and Portuguese only have part of the launcher. Lunaria follows the language of Plasma; see [docs/TRANSLATIONS.md](docs/TRANSLATIONS.md) to add one.

[docs/FEATURES.md](docs/FEATURES.md) lists every feature of the LunariaOS videos and how it is done here.

## Known limits

- **App content** keeps the structure of KDE apps: the theme changes their look and their toolbars, not what is in their windows. Dialogs inside System Settings and Discover keep KDE's small corners.
- **Dolphin 26.12** draws its files up to the edges of the window; older versions show them on a rounded card.
- **Translucent windows** need Kvantum and a compositor with blur. Apps that draw their own background (Electron apps, Firefox) stay opaque.
- **Animations** need a graphics card. Without one, KWin turns them off.
- **Plasma 6.0**: the lock screen stays KDE's own. The clipboard cards need Plasma 6.1, the automatic light and dark mode 6.5.
- **Lock screen and notifications**: Plasma reads them from its own packages. Scripts run at each login (`~/.config/plasma-workspace/env/lunaria-*.sh`) make a copy with the Lunaria parts, so they follow the updates of Plasma. When a part does not load, KDE's own takes over.
- **Accent colour**: folders, app icons and Konsole's colours do not follow it.
- **Player**: no "like" button, because players do not share that action on Linux.
- **Terminal messages** of the installer are in English only.

## Uninstall

Run the install command again and choose **3) Uninstall**, or directly:

```bash
curl -fsSL https://raw.githubusercontent.com/noamroger/LunariaKde/main/get.sh | bash -s -- --uninstall
```

If you installed by hand, run `./uninstall.sh` from the archive folder. Uninstalling restores the settings saved before Lunaria, puts back your previous login screen (with `sudo`) and KDE's lock screen, and removes the Lunaria files. Log out afterwards. The Bibata cursor and the DM Sans font stay installed, since other themes can use them, and your Lunaria choices stay in `~/.config/lunariarc` for a later install.

To go back to an older version, uninstall, then install it with `--version v1.8.5`.

## Repository layout

```
get.sh                     one-line install, update and uninstall
install.sh, uninstall.sh   run the modules of install.d/ (one part of the theme each)
set-*.sh                   launcher logo, clock style, animations
settings/                  Lunaria Settings and the scripts behind it
look-and-feel/             light and dark global themes: bar layout, loading and logout screens
color-schemes/, kvantum/, union/, apps/, konsole/    KDE and Qt apps
gtk/, firefox/             GTK apps and Firefox
aurorae/                   window frames
kwin-effects/, kwin-tabbox/, kwin-scripts/    animations, Alt+Tab, desktop indicator
desktoptheme/              Plasma's own widgets, bar and popups
plasmoids/                 Index, Activity Bar, clock, notifications, weather, separator, spacer
krunner/, shell/           changes to KRunner and to Plasma's shell, applied at each login
lockscreen/, sddm/         lock and login screens
icon-theme/, icons/        icon set and launcher logos
wallpapers/, wallpaper-plugin/    pictures and the dynamic wallpaper
translations/              one .po file per language
changes/                   release notes in progress, one file per branch
tools/                     generators, design tokens, checks, test session
docs/                      contributing, features, translations, pictures
```

## Development

- `main` = production. Every push to `main` runs the checks, then, if the number in `VERSION` is new, publishes the `vX.Y.Z` release with the `lunaria-kde.tar.gz` archive. The one-line install uses that release.
- `dev` = work in progress. The checks (CI) run on every push, and `get.sh --dev` installs it.
- To ship a version: work on `dev`, bump `VERSION`, run `tools/changelog.py X.Y.Z` to turn `changes/` into its section of `CHANGELOG.md` (it becomes the release notes), then merge `dev` into `main`.
- [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) explains how to work on the theme. Colors and shapes live in `tools/lunaria/tokens.py`, the drawings in the generators next to it. After a change, run `python3 tools/generate.py` and commit the generated files (CI checks they are up to date). Wallpaper PNGs are rendered with `tools/render-wallpapers.sh` (needs Node and Playwright).

## Credits

- The Kvantum style started from [KvLibadwaita](https://github.com/GabePoel/KvLibadwaita) by GabePoel (GPL-3.0, see `kvantum/LICENSE-KvLibadwaita`).
- Monochrome symbols: [Phosphor Icons](https://phosphoricons.com) (MIT).
- The Union style starts from KDE's own Breeze style for Union (BSD-2-Clause, see `union/lunaria/LICENSE.breeze`).
- Some screens start from the files of KDE Plasma, which are patched or replaced on your computer.
- Downloaded at install time: the [Bibata cursor](https://github.com/ful1e5/Bibata_Cursor) and [DM Sans](https://fonts.google.com/specimen/DM+Sans). With `--no-icons` only: the [WhiteSur icons](https://github.com/vinceliuice/WhiteSur-icon-theme).
- Weather data: [Open-Meteo](https://open-meteo.com).

This theme is not affiliated with LunariaOS or the Dimension Team.

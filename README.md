# Lunaria for KDE Plasma 6

An unofficial KDE Plasma 6 theme inspired by LunariaOS.

> [!IMPORTANT]
> **This is not LunariaOS, and it is not made by its team.** It is an unofficial, personal project. It is not affiliated with, endorsed by or supported by LunariaOS or the Dimension Team.
>
> **It is made with AI.** The code, the drawings and the texts are written by an AI, directed by one person. Expect rough edges.
>
> **What it is for:** enjoying a similar look on KDE Plasma while waiting for the official release of LunariaOS. It is a theme based on what their public videos and screenshots show, not a preview of the real system, which will be its own thing. When it comes out, use the original.
>
> Please do not report problems with this theme to the LunariaOS team: [open an issue here](https://github.com/noamroger/LunariaKde/issues) instead.

![The light version, with files and the music player](docs/preview.png)

![The dark version, with the control center](docs/preview-dark.png)

| | |
|---|---|
| ![Launcher](docs/preview-launcher.png) | ![Clock panel](docs/preview-clock.png) |
| ![Alt+Tab](docs/preview-alttab.png) | ![Settings app](docs/preview-settings.png) |
| ![Notification center](docs/preview-notifications.png) | ![Lock screen](docs/preview-lock.png) |

<details>
<summary>Animations (slowed down)</summary>

![Window animations](docs/animations.gif)

</details>

These are pictures of this theme, not of LunariaOS. They come from a Plasma 6.6 test session: the hardware, the track and the weather are simulated.

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/noamroger/LunariaKde/main/get.sh | bash
```

A menu lets you install (light or dark), update or uninstall. When it is done, **log out and back in**.

It works on Debian, Ubuntu, Fedora, Arch and openSUSE with KDE Plasma 6. Your settings are saved first, and uninstalling puts them back. Do not run it as root: `sudo` asks for your password when a package is missing and for the login screen.

As with any script from the internet, [read it](get.sh) before you run it.

## Uninstall

```bash
curl -fsSL https://raw.githubusercontent.com/noamroger/LunariaKde/main/get.sh | bash -s -- --uninstall
```

This brings back the settings saved before Lunaria, your login screen and KDE's lock screen. Log out afterwards. The Bibata cursor and the DM Sans font stay, since other themes can use them, and your choices stay in `~/.config/lunariarc` for a later install.

To go back to an older version, uninstall, then install with `--version v1.8.5`.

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

[docs/FEATURES.md](docs/FEATURES.md) compares each feature seen in the LunariaOS videos with what this theme does.

## Settings

**Lunaria Settings**, in the launcher and in *System Settings › Appearance & Style*, changes the version, accent colour, transparency, density, wallpaper, logo, bar, animations, Alt+Tab and lock screen clock, and updates the theme. An update keeps your choices, and one that fails brings the previous version back.

Once a day, Lunaria asks GitHub if a new release is out and shows a notification with **Update** and **What's new**. Nothing is installed without you. Turn it off under *Updates*, or with `--no-update-check`. Versions installed with `--dev` do not check, and 1.8.5 or older needs one last manual update to get this.

| Keys | Action |
|---|---|
| `Super` | Index, the launcher |
| `Alt+Space` | KRunner |
| `Alt+Tab` | switch windows |
| `Meta+W` | Overview |
| `Meta+N` | "Do not disturb" on or off |

<details>
<summary>Install options</summary>

Add them after `bash -s --`, for example:

```bash
curl -fsSL https://raw.githubusercontent.com/noamroger/LunariaKde/main/get.sh | bash -s -- --install --dark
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
| `--no-update-check` | do not look for new releases |
| `--no-icons` | WhiteSur (or Papirus) icons instead of the Lunaria icon set |
| `--no-sddm` | keep your login screen (the Lunaria one is installed system-wide with `sudo`) |
| `--no-packages` | do not install any package |
| `--no-download` | do not download the cursor and the font |

An update remembers these options. To undo a `--no-…` one, use it without `no-`: `--gtk`, `--icons`, `--sddm`…

`--dev` and `--version` alone still open the menu.

</details>

<details>
<summary>Requirements</summary>

- **KDE Plasma 6** on Debian 13 "Trixie", Ubuntu/Kubuntu 24.10+, Fedora KDE, Arch, openSUSE Tumbleweed…
  - Debian/Ubuntu: `sudo apt install kde-plasma-desktop`
  - Fedora: `sudo dnf install @kde-desktop-environment`
  - Arch: `sudo pacman -S plasma-meta`
- A running Plasma session, preferably **Wayland** (smoother blur and animations).
- The Lunaria login screen needs **SDDM** (the usual KDE login manager), version 0.21 or later with Qt 6. The installer also turns off SDDM's on-screen keyboard (`InputMethod=` in `/etc/sddm.conf.d/lunaria.conf`), which otherwise pops up over the login screen as soon as you click the password field.
- The installer adds these packages: the **Aurorae** decoration engine (`kwin-style-aurorae` on Debian/Ubuntu, `aurorae` elsewhere, a separate package since Plasma 6.3), **Kvantum**, the Inter and JetBrains Mono fonts, and `git`/`curl`. Only the missing ones are installed.
- Optional: **KDE Connect** for the phone pill of the bar.

</details>

<details>
<summary>Install by hand, and scripts</summary>

1. Download `lunaria-kde.tar.gz` from the [latest release](https://github.com/noamroger/LunariaKde/releases/latest).
2. `tar -xzf lunaria-kde.tar.gz && cd lunaria-kde`
3. `./install.sh`, or `./install.sh --dark`. `./uninstall.sh` removes it.

The choices of Lunaria Settings also exist as scripts, in `~/.local/share/lunaria-kde/` after a one-line install:

```bash
./set-logo.sh crescent            # or ~/Pictures/my-logo.svg
./set-clock-style.sh stacked      # bold, classic, inverted, stacked, text, one
./set-motion.sh reduced           # or full
./settings/lunaria-settings.sh    # everything else: prints its commands
```

</details>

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

## About the project

- **Unofficial.** The name, the design and the idea of LunariaOS belong to its team. Their public videos and screenshots are the only source: no logo, wallpaper, icon or code of theirs is in this repository.
- **Made with AI.** An AI writes the code, draws the wallpapers and most icons, and runs the tests, in simulated sessions. One person decides what to build and tries the result on their computer.
- **Personal.** No promise of support or of a next version.

[docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) explains how the repository is organised.

## Credits

- The Kvantum style started from [KvLibadwaita](https://github.com/GabePoel/KvLibadwaita) by GabePoel (GPL-3.0, see `kvantum/LICENSE-KvLibadwaita`).
- Monochrome symbols: [Phosphor Icons](https://phosphoricons.com) (MIT).
- The Union style starts from KDE's own Breeze style for Union (BSD-2-Clause, see `union/lunaria/LICENSE.breeze`).
- Some screens start from the files of KDE Plasma, which are patched or replaced on your computer.
- Downloaded at install time: the [Bibata cursor](https://github.com/ful1e5/Bibata_Cursor) and [DM Sans](https://fonts.google.com/specimen/DM+Sans). With `--no-icons` only: the [WhiteSur icons](https://github.com/vinceliuice/WhiteSur-icon-theme).
- Weather data: [Open-Meteo](https://open-meteo.com).

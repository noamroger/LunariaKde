# LunariaOS features and how Lunaria reproduces them

This is an unofficial theme, not affiliated with LunariaOS or the Dimension Team.

This catalog lists every feature visible in the LunariaOS presentation videos
(kept outside the repository as reference material) and how this theme
reproduces it on KDE Plasma 6. Nothing from LunariaOS is copied: logos,
wallpapers, icons and code are original or come from the credited projects.

Status: **Done** (shipped), **Changed** or **Replaced** (done another way),
**Partial** (close but not identical, see notes), **Not reproduced** (with the reason).

## Session

| # | Feature in the videos | Lunaria | Status |
|---|---|---|---|
| 1 | **Login screen**: wallpaper, date and a large clock at the top, avatar + user name and a rounded password field centered at the bottom, small round buttons in the bottom corners | SDDM theme `lunaria` (`sddm/lunaria`, Qt 6 / SDDM 0.21+): one menu bottom left for users, sessions and keyboard layouts, a power menu bottom right, network and battery top right. Installed with sudo, `--no-sddm` skips it | Done |
| 2 | **Lock screen**: same layout as the login screen, the clock moves up when the password field appears | `lockscreen/LockScreen.qml`. Plasma 6 reads the lock screen from the shell package, so `lunaria-shell.sh` (run at login from `~/.config/plasma-workspace/env`) copies that package to `~/.local/share` with the Lunaria lock screen in it. Same corner menus and status as the login screen; a dark disc opens on the desktop when it unlocks. If the file fails, KDE's own lock screen opens | Done |
| 2b | **Leaving**: the concept shows no logout screen | `contents/logout` of both global themes, in the same family: round glass buttons over the blurred desktop, a ring for the countdown. If the file fails, KDE's own screen opens | Done |
| 4 | **Start animation** while the desktop loads: flat blue disc on a blurred sky | Lunaria KSplash theme inside both global themes (`contents/splash`), light and dark | Done |
| 3 | **Clock styles** (Customization app, WIP in the video): Classic, Inverted, Stacked, Text ("twelve o'clock"), One | Bold (default) and the five others, in Lunaria Settings or with `set-clock-style.sh`, for the lock screen and the login screen | Done |

## Taskbar ("Activity Bar")

| # | Feature | Lunaria | Status |
|---|---|---|---|
| 4 | One floating bar at the bottom in dark slate glass, rounded | `lunaria` Plasma style, floating panel | Done |
| 5 | Left: moon logo, a thin separator, pinned and running apps | Index launcher (#9), separator, task manager | Done |
| 6 | The logo keeps the same place in the bar whether the bar floats or touches the screen edges | `org.lunaria.edgespacer` widgets at both ends: 8 px while floating, 0 when a window touches the bar (the Plasma style's side margins are 8 px narrower to keep the floating look) | Done |
| 7 | Right: music pill (cover + title), wifi/battery pill, date and time | `org.lunaria.activitybar`: music and status pills, the second opens a control center. `org.lunaria.clock`: "Mon 15 14:23", with a panel for the calendar, weather, timer and world clocks | Done |
| 8 | Music pill opens a glass player tinted with the album colors (seek bar, controls) | Player card: tint from the cover, seek, shuffle, repeat, volume | Done |
| 8b | Timer pill ("8:42") and phone pill ("Connected to Pixel 10 Pro") | The timer of the Lunaria clock; the phone through KDE Connect, when it is installed and paired | Done |

## Launcher and search

| # | Feature | Lunaria | Status |
|---|---|---|---|
| 9 | **Index launcher**: "Search anything" field, category pills (All apps, Productivity, Developing, Multimedia, Games, Social), 5-column app grid, user name with power / files / list buttons at the bottom; the power button opens a small menu with Sleep, Log out and Shut down (1.5.2) | `org.lunaria.index` widget in the bar. The pills are the LunariaOS categories, after the favorites and recent apps; the list button switches the grid to a list | Done |
| 10 | **Index Search**: a small centered search box with "View all apps" that expands into the app grid | Dropped in 1.5.1: `Super` opens the Index launcher and `Alt+Space` opens KRunner, one thing per key | Replaced |
| 11 | Search results look like the rest of the system | KRunner (`Alt+Space`) centered on screen, with the field, the groups and the rows of Index | Done |

## Windows and apps

| # | Feature | Lunaria | Status |
|---|---|---|---|
| 12 | Light and dark windows, very rounded, soft large shadows | Lunaria / Lunaria Dark color schemes, Aurorae decorations, KvLunaria app style | Done |
| 13 | Title bar buttons: dash, filled rounded square, cross | Aurorae Lunaria buttons | Done |
| 14 | You can make out what is behind windows (light translucency, blurred) | Apps and title bars let the blurred desktop through, three levels in Lunaria Settings, with KWin blur behind (Kvantum translucent windows + Aurorae). Video players, image and document viewers, editors and creative apps stay opaque | Done |
| 15 | Rounded text fields, pill buttons, rounded selections in lists and grids | Plasma style `lineedit` and `viewitem`, Kvantum widgets | Done |
| 16 | Desktop icons with rounded glass selection squares | Plasma style `viewitem` (used by the desktop folder view) | Done |
| 17 | Window open: frosted glass pane that rises and clears; minimize into the taskbar icon | `lunaria_open`, `lunaria_minimize` KWin effects with the glass shader | Done |
| 18 | Popups appear blurred then sharp | Activity Bar cards | Done |
| 19 | **Weather** app: sidebar with cities (temperature and local time), Add, Standby, Settings; big temperature with "feels like", condition, high and low on a live sky; daily list, hourly graph, sunrise and sunset with a countdown | `org.lunaria.weather` widget: same layout on the desktop or in a popup from the bar. Open-Meteo data (no key), cities found with Open-Meteo geocoding, sky and weather icons drawn in code. The window buttons of the app are replaced by refresh and Standby | Done |
| 19b | Customization and Settings apps | **Lunaria Settings** (`settings/org.lunaria.settings`): accent, transparency, density, wallpaper, bar, animations, clock styles, updates. The rest stays in System Settings | Partial |
| 19c | Clock and "UI Test" apps | Timer and world clocks are in the clock panel; "UI Test" is an application of LunariaOS | Partial |

## Look

| # | Feature | Lunaria | Status |
|---|---|---|---|
| 20 | Wallpapers: blue abstract disc, clouds day/night, glass; they go from day to night | **Lunaria Dynamic** wallpaper: day, evening and night with the real sunrise and sunset. Original sets Arc, Dunes, Silk, Halo and Clouds, plus Glass | Done |
| 21 | Automatic light / dark switching | Lunaria by day, Lunaria Dark by night (Plasma 6.5+) | Done |
| 22 | Colorful glossy icons, white rounded cursor, geometric font | Lunaria icon theme (`icon-theme/Lunaria`: original drawings for apps, folders and files, monochrome symbols from Phosphor Icons for toolbars, sidebars, settings and states, Breeze for the rare rest), Bibata Modern Ice, DM Sans | Done |
| 23 | Notifications stacked in dark glass at the bottom right | Own cards (`org.lunaria.notifications`): actions, reply, progress, counter; Plasma's popups are turned off | Done |
| 24 | One-key multitasking | `Super` alone opens the Index launcher; the Overview is on `Meta+W` | Changed |

## LunariaOS 2026 screenshots (Lunaria 1.7)

Matched to newer screenshots of LunariaOS (light and dark desktops, Settings,
Files, lock screen, terminal, clipboard).

| # | Feature in the screenshots | Lunaria | Status |
|---|---|---|---|
| 25 | Taskbar: an almost black navy glass, crescent-and-star logo, a short light line, app icons without tiles, a short white bar under the app in use and a dot under the other open apps | Darker `lunaria` Plasma style, `sparkle` logo (default, original drawing), `org.lunaria.separator`, `widgets/tasks.svg` indicators, a faint rounded tile on hover and behind an open popup | Done |
| 26 | Right side: outlined pills for the music, "Do not disturb" and status (wifi, Bluetooth, volume, battery %), a plain "Sat 21 22:57" clock and a ring with the number of notifications | Activity Bar pills (DND and status reworked), clock with a fixed medium font, `org.lunaria.notifications` ring and glass notification center (Do not disturb, Clear all) | Done |
| 27 | Window frame: 4 px translucent rim, 24 px corners, title in the middle; buttons grouped in one pill (white on light windows, dark grey on dark ones); maximize and restore drawn as two overlapping squares | Aurorae: each button draws its part of the pill | Done |
| 28 | Very rounded windows with a light rim; dark mode in near-black with `#17191D` cards | 24 px radius, 4 px rim, Lunaria Dark palette, own Kvantum style | Done |
| 29 | Sidebar selection filled with the blue accent, white text, rounded | KvLunaria item views (`#4781FF`, 7 px radius) | Done |
| 30 | Launcher: selected category pill white with dark text | Index category pills | Done |
| 31 | Lock screen: huge bold clock, glass music card tinted with the album, album pill, user picture and name side by side, wide glass password field with an eye | `bold` clock style (default), `MusicCard.qml`, new user row and field; the SDDM login screen shares the clock, user row and field | Done |
| 32 | Terminal in dark see-through glass, tabs as pills | Lunaria Konsole profile and colors (82 % opaque, blur). Pill tabs and a "+" button | Done |
| 33 | Dark wallpaper with the edge of a huge glowing blue disc and diagonal beams | Original **Arc** / **Arc Night** wallpapers (default; Arc Night on the lock and login screens) | Done |
| 34 | Settings / Files / Notes / Music apps with split sidebar cards | These are LunariaOS applications; KDE apps keep their layouts with the Lunaria colors | Not reproduced |
| 35 | Clipboard popup: glass card, "Clear all" pill, rows as rounded cards | Clipboard page of the control center (Plasma 6.1+) | Done |

## Not in the videos

What the videos do not show, designed in the same style: GTK, libadwaita and
Firefox themes, Alt+Tab, the previews of the bar, the desktop indicator, the
volume and brightness pill, Plasma's widget explorer and edit mode.

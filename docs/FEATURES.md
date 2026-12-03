# LunariaOS features and how Lunaria reproduces them

This catalog lists every feature visible in the LunariaOS presentation videos
(kept outside the repository as reference material) and how this theme
reproduces it on KDE Plasma 6. Nothing from LunariaOS is copied: logos,
wallpapers, icons and code are original or come from the credited projects.

Status: **Done** (shipped), **New** (added in this release),
**Partial** (close but not identical, see notes), **Not reproduced** (with the reason).

## Session

| # | Feature in the videos | Lunaria | Status |
|---|---|---|---|
| 1 | **Login screen**: wallpaper, date and a large clock at the top left, avatar + user name and a rounded password field centered at the bottom, small round buttons in the bottom corners | SDDM theme `lunaria` (`sddm/lunaria`), same layout, Qt 6 / SDDM 0.21+ | New |
| 2 | **Lock screen**: same layout as the login screen, the clock moves up when the password field appears | Lunaria lock screen in the global theme (`look-and-feel/*/contents/lockscreen`) | New |
| 3 | **Clock styles** (Customization app, WIP in the video): Classic, Inverted, Stacked, Text ("twelve o'clock"), One | `set-clock-style.sh classic\|inverted\|stacked\|text\|one` changes both the lock screen and the login screen | New |

## Taskbar ("Activity Bar")

| # | Feature | Lunaria | Status |
|---|---|---|---|
| 4 | One floating bar at the bottom in dark slate glass, rounded | `lunaria` Plasma style, floating panel | Done |
| 5 | Left: moon logo, a thin separator, pinned and running apps | Kickoff replaced by the Index launcher (#9), separator, task manager | Done |
| 6 | The logo stays centered in its corner whether the bar floats or touches the screen edges | `org.lunaria.edgespacer` widget compensates the floating margin | New |
| 7 | Right: music pill (cover + title), wifi/battery pill, date and time | `org.lunaria.activitybar` widget + digital clock "Mon 15 14:23" | Done |
| 8 | Music pill opens a glass player tinted with the album colors (seek bar, controls) | Player card: tint from the cover, seek, shuffle, repeat, volume | Done |
| 8b | Timer pill ("8:42") and phone pill ("Connected to Pixel 10 Pro") | KDE has no system timer service to read; KDE Connect would be needed for the phone | Not reproduced |

## Launcher and search

| # | Feature | Lunaria | Status |
|---|---|---|---|
| 9 | **Index launcher**: "Search anything" field, category pills (All apps, Productivity, Developing, Multimedia, Games, Social), 5-column app grid, user name with power / files / list buttons at the bottom | `org.lunaria.index` widget in the bar | New |
| 10 | **Index Search**: a small centered search box with "View all apps" that expands into the app grid | Same widget, opened at the center of the screen with `Alt+Space` | New |
| 11 | Search results look like the rest of the system | KRunner (`Alt+F2`) centered on screen, with Lunaria text fields and highlights | New |

## Windows and apps

| # | Feature | Lunaria | Status |
|---|---|---|---|
| 12 | Light and dark windows, very rounded, soft large shadows | Lunaria / Lunaria Dark color schemes, Aurorae decorations, KvLunaria app style | Done |
| 13 | Title bar buttons: dash, filled rounded square, cross | Aurorae Lunaria buttons | Done |
| 14 | You can make out what is behind windows (light translucency, blurred) | Kvantum translucent windows (90 % opaque) + KWin blur behind, video players stay opaque | New |
| 15 | Rounded text fields, pill buttons, rounded selections in lists and grids | Plasma style `lineedit` and `viewitem`, Kvantum widgets | New |
| 16 | Desktop icons with rounded glass selection squares | Plasma style `viewitem` (used by the desktop folder view) | New |
| 17 | Window open: frosted glass pane that rises and clears; minimize into the taskbar icon | `lunaria_open`, `lunaria_minimize` KWin effects with the glass shader | Done |
| 18 | Popups appear blurred then sharp | Activity Bar cards | Done |
| 19 | Weather, Settings, Clock, "UI Test" and Customization apps | These are LunariaOS applications, not a theme; KDE's own apps take the Lunaria style instead | Not reproduced |

## Look

| # | Feature | Lunaria | Status |
|---|---|---|---|
| 20 | Wallpapers: blue abstract disc, clouds day/night, glass | Original Halo, Halo Night, Clouds, Clouds Night, Glass | Done |
| 21 | Automatic light / dark switching | Lunaria by day, Lunaria Dark by night (Plasma 6.5+) | Done |
| 22 | Colorful glossy icons, white rounded cursor, geometric font | WhiteSur icons, Bibata Modern Ice, DM Sans | Done |
| 23 | Notifications stacked in dark glass at the bottom right | Plasma notifications with the Lunaria style | Done |
| 24 | One-key multitasking | `Super` alone opens the Overview | Done |

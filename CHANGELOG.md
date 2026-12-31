# Changelog

Every release of Lunaria is listed here. The release workflow copies the
section of the version being published into the GitHub release notes, so
each new version needs its own `## X.Y.Z` section before VERSION is bumped
on `main` (CI checks it).

## 2.0.0

*Unofficial theme, made with AI. It is not affiliated with LunariaOS or the
Dimension Team, and only fills the wait for the official release.*

Lunaria 2.0 is a rewrite of nearly everything you see. What still looked like
stock KDE has been redrawn in the style of LunariaOS: the apps, the windows, the
notifications, the clock, the control center, Alt+Tab, the GTK apps and the
icons. A settings app now holds every choice, in one window.

### Highlights
- **Lunaria Settings**: accent colour, transparency, density, wallpaper, bar,
  animations and updates, without a terminal.
- **A real control center** in the bar, with Wi-Fi, Bluetooth, sound, brightness,
  power modes, clipboard and your phone.
- **Own notifications, volume pill, clock panel and timer** in place of Plasma's.
- **New look for the KDE and GTK apps**, with pill buttons, rounded cards and one
  set of icons.
- **New window frame, Alt+Tab and animations**, one motion for the whole desktop.
- **A wallpaper that follows the sun**, in five sets.
- **Lunaria tells you when a new version is out**, and installs it only if you ask.
- **Updates keep your choices**, and one that fails puts the previous version back.

### Lunaria Settings and updates
- **Lunaria tells you when a new version is out.** Once a day the bar asks GitHub
  for the last release, and a notification offers "Update" and "What's new". The
  update opens a terminal and keeps your choices; nothing is installed without
  you. Each version is announced once. Turn it off in Lunaria Settings, under
  Updates, or with `--no-update-check`. Development versions (`--dev`) do not
  check. Lunaria 1.8.5 and older need one last update by hand to get this.
- **Lunaria Settings: every choice in one window, without a terminal.** Open it
  from the launcher, or in System Settings under Appearance & Style. It sets
  light, dark or automatic, the accent colour, the transparency, the density, the
  wallpaper, the launcher logo, the bar, the status pill, the animations,
  Alt+Tab, the clock of the lock screen, and it updates Lunaria.
- **Accent colour.** Seven more colours, or your own. It reaches the bar and its
  popups, the KDE and GTK apps, the lock and logout screens, the loading screen,
  and the login screen when you ask for it.
- A very light or very dark accent colour of your own is adjusted, so that words
  and symbols on it stay readable.
- **Transparency and density.** More, standard or no transparency; a compact,
  standard or roomy bar, with buttons and lists to match in the KDE apps.
- **An update keeps your choices.** Options such as `--union`, `--no-gtk` or
  `--firefox` are remembered, and so are light, dark or automatic mode, the
  launcher logo, another Alt+Tab switcher, the height and place of the bar and
  the settings of the Lunaria widgets. Choices are in `~/.config/lunariarc`.
- `--defaults` forgets your choices and installs Lunaria as new. `--gtk`,
  `--icons`, `--sddm` and the like undo an earlier `--no-…` option.
- **An update that fails puts the previous version back,** with your settings:
  no connection, damaged download, error, or window closed in the middle. Lunaria
  Settings shows how the last update went.
- The menu of the one-line install has an "Update" choice that keeps everything.
- Turning off the GTK or Firefox theme now removes it at the next update.
- The installer asks for your password only when a package is really missing.
- `install.sh --help` lists every option.

### Bar and control center
- **Control center.** The status pill of the Activity Bar opens a real control
  center: tiles for Wi-Fi, Bluetooth, "Do not disturb", dark mode, night light
  and the power mode, sliders for the volume and the brightness, the battery
  and the clipboard. What your computer does not have is not shown.
- **Change things without opening the settings.** The arrow of a tile opens its
  page: join a Wi-Fi network and type its password (KDE's own window opens for
  company networks), connect a Bluetooth device,
  choose the sound output and the microphone, set the volume of each app and
  the brightness of each screen, pick a power mode or keep the computer awake.
- **Your phone in the bar.** With KDE Connect, a pill announces the phone when it
  connects, then shows its battery. The control center can make it ring, open
  its files and send it your clipboard.
- **Clipboard as cards.** Click one to copy it again, or use "Clear all"
  (Plasma 6.1 or newer).
- Scroll on the status pill to change the volume.
- **Background apps moved into the status pill.** Their icons sit next to the
  network and the battery, and in the control center, with the same clicks and
  menus. Plasma's own tray and its arrow are hidden. The tray comes back while
  you edit the panel, or for good in the settings of the Lunaria Activity Bar.
- **Window previews of the bar.** The picture comes first, larger and with
  rounded corners; the title and the close button are below it.
- The bar only pins apps that are installed.
- The Plasmusic Toolbar widget is no longer downloaded: the Activity Bar plays
  that part.

### Clock, timer and weather
- **A clock with everything about time in one panel.** Click the time in the
  bar: a glass panel shows the calendar and the events of each day, the
  weather, a timer and world clocks. It replaces Plasma's digital clock and
  calendar.
- **A timer in the bar.** Start it from the clock: a blue pill counts down next
  to the status pill, with every panel closed. It survives a restart of Plasma,
  and a notification with a sound tells you when it ends.
- **World clocks** with the difference with your own time, and the **weather**
  of the city you choose (the one of the weather widget if you use it). Nothing
  is sent to Open-Meteo before you choose a city.
- The clock follows the 12 or 24 hour format of your region; Lunaria used to
  force 24 hours. You can still choose one in the settings of the clock.
- The panel shows the time in the style chosen with `set-clock-style.sh`.
- Updating keeps the settings of your clock: calendars, time zones, first day of
  the week, seconds, date format. `--keep-layout` keeps the old clock: add
  "Lunaria Clock" to the bar yourself.

### Notifications, volume and brightness
- **Notifications in Lunaria's own cards.** They stack above the ring at the
  right end of the bar: app icon or contact picture, action buttons, reply
  field, picture preview, progress of copies and downloads with pause and
  cancel, and a ring around the close button that shows the time left. The card
  under the pointer stays. When many arrive at once, four show and a counter
  tells how many wait.
- **New notification center.** Click the ring at the end of the bar: history
  grouped by app, Clear all, and "Do not disturb" for one hour, until this
  evening, until tomorrow or always. A middle click on the ring turns "Do not
  disturb" on or off. When it ends, one card says how many notifications you
  missed.
- **Volume and brightness in a small pill** just above the bar, also for the
  microphone, keyboard layout, power mode, touchpad and every other indicator of
  Plasma. Volume above 100 % is shown in amber.
- **Meta+N turns "Do not disturb" on and off.** The keys can be changed in
  System Settings, under Shortcuts.
- A discreet bell stays in the bar when there is nothing new, so the history and
  "Do not disturb" are always one click away.
- Notifications of programs that Plasma cannot identify (scripts, `notify-send`)
  are kept in the center too.
- Plasma's own notification applet is turned off in the system tray, and with it
  its global shortcut for "Do not disturb". If you turn it on again in the tray
  settings, Lunaria's cards leave the popups to it. After you turn it off
  yourself, log out and back in: until then Plasma still shows its popups.
- At login, a small check turns Plasma's popups back on if the ring was removed
  from the bar or does not load.
- `install.sh --no-notifications` keeps Plasma's popups and indicators.

### Launcher and search
- **Favorites and recent apps in Index.** The first page starts with your
  favorites, shared with Plasma's other launchers, then the last apps you used.
  Both can be turned off in the settings of the launcher.
- **Right click on an app or a result.** Add it to the favorites, pin it to the
  bar, open one of its recent files or actions, edit it, hide it.
- **Everything from the keyboard.** Arrows, Page Up and Page Down move in the
  apps or results, `Ctrl+Tab` changes category, the Menu key (or `Shift+F10`)
  opens the menu of the selected app, `Tab` goes to the pills and the buttons.
  Typing always searches.
- **LunariaOS categories.** Productivity, Developing, Multimedia, Games, Social,
  Internet, Education and System replace the menus of the distribution. Empty
  ones stay hidden.
- **Grouped search results.** The best match is a larger card, the others are
  sorted under the name of their kind, in Index as in KRunner.
- **KRunner looks like Index.** Wide glass field, no more empty column on the
  left, one row design for both.

### Windows, Alt+Tab and animations
- **The LunariaOS window frame.** Windows have a 4 px translucent rim that takes the
  tint of what is behind it, rounder corners (24 px) at the top and at the bottom,
  and a soft shadow, wider for the window in use.
- **Window buttons.** One larger pill with a soft shadow, and the two overlapping
  squares for maximize as well as restore. The whole height of the title bar
  reacts to the click, and the close button turns red under the pointer.
- **Window titles** are larger, no longer bold, and closer to the middle of the window.
- Title bars are as see-through as the apps, with the same blur behind.
- **A new Alt+Tab.** Your windows appear side by side on the same glass as the
  rest of Lunaria, with large live pictures cut to the real shape of each
  window. A blue frame glides from one to the next. The mouse, the arrow keys,
  the close button and a middle click (to close) all work.
- **Desktop indicator.** When you change virtual desktop, a small glass pill
  above the bar shows a map of your desktops and the name of the new one.
- **Windows glide to their new size.** Maximizing, going full screen, or sending a window to a half or a quarter of the screen (and back) is now one smooth movement. Plasma does not animate halves and quarters at all.
- **Menus grow out of the pointer.** Menus and lists rise from where you clicked, tooltips fade, and they leave quickly.
- **One motion for the whole desktop.** Windows, popups, menus, notifications and widgets now share one curve and one set of durations. They start fast, end softly and no longer bounce, as on LunariaOS.
- **The animation speed of System Settings applies everywhere.** Widgets follow it too, at once, and "Instant" turns every Lunaria animation off. An update no longer sets it back to normal.
- Windows without an icon in the bar fade away when minimized, instead of vanishing.
- **Reduced motion.** `set-motion.sh reduced` (or `install.sh --reduce-motion`) keeps short fades only: no window, menu, desktop or widget moves. `set-motion.sh full` brings the movements back. Your choice is kept at the next update.

### KDE apps
- **New look for the KDE and Qt apps.** Every control is now drawn for Lunaria,
  in light and dark: pill buttons and tabs, toolbar buttons grouped in pills as
  in LunariaOS, rounded fields, tall menu rows with a rounded highlight, new
  check boxes, sliders and progress bars, and group boxes and tab pages as
  cards. The lines between the toolbar, the sidebar and the content are gone.
- **Keyboard focus is easy to see:** a blue ring around the button or field. The
  button that Enter presses has a blue outline.
- **KDE apps laid out as in LunariaOS.** Short toolbars of icons, grouped in
  pills, in Dolphin (back and forward, then search, view, sort and menu),
  Gwenview, Okular, Ark, Kate and KWrite. The menus of Kate and Okular move to a
  button at the end of the toolbar; Ctrl+M shows the menu bar again.
- Dolphin shows the files on a rounded card beside its sidebar.
- **Konsole has pill tabs and a "+" button** instead of a toolbar. Its menu is in
  a right click.
- **Lunaria colours for code** in Kate, KWrite and the other editors of KDE,
  light and dark. They follow the color scheme by themselves, unless you chose a
  theme in the editor.
- Dolphin hides its status bar, which covered the corner of the files card. It
  comes back in the menu, under Show Status Bar.
- `--no-app-layouts` keeps the toolbars and menus of the apps as they are.
- **Experimental style for Union, Plasma 6.8's new style engine.** Install with
  `--union` and the KDE apps, System Settings and Discover included, get the
  pills, cards and switches of Lunaria from Union instead of Kvantum. The same
  style serves the light and dark versions and follows the accent of the color
  scheme, also when you switch between light and dark. Union is still in
  development at KDE: Kvantum stays the default, and
  installing again without `--union` goes back to it.

### GTK, Flatpak and Firefox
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

### Plasma's own widgets
- **Plasma's own widgets are drawn for Lunaria.** Buttons, check boxes, radio buttons, switches, sliders, scroll bars, progress bars,
  tabs, lists, headers and the calendar no longer use the Breeze drawings: thin
  glass surfaces, round corners, one accent.
- **Desktop widgets on rounded glass.** The calculator, calendar, clipboard and
  the others blur the wallpaper behind them. The analog clock, the notes and the
  timer have new faces.
- **New widget explorer and edit mode.** The explorer floats and shows one card
  per widget. The desktop shrinks to a rounded page with the tool bar as a
  separate bar above it, and the empty space of the panel is a soft tint instead
  of a solid blue block. The panel settings follow the same style.

### Icons and wallpapers
- **One set of monochrome icons.** Toolbars, menus, sidebars, settings, the
  system tray and the state icons share thick, rounded symbols that follow the
  text colour, in light and dark. GTK apps get the same ones.
- **A common shape for settings, widgets and system tools.** At large sizes (the
  widget list, the launcher) they are a white rounded tile with a coloured
  symbol, instead of icons from several packs. Brand icons such as Firefox keep
  their own look.
- Folders in ten more colours, and new icons for message boxes.
- Folders are brighter, without a grey outline, with a white symbol.
- The WhiteSur icon pack is no longer downloaded or used. `--no-icons` still
  installs it instead of the Lunaria icons. Papirus is no longer installed
  either; packs already on the computer stay there.
- **The wallpaper follows the sun.** The new *Lunaria Dynamic* wallpaper goes
  from day to evening to night, slowly, at the real sunrise and sunset of your
  time zone. They are computed on your computer: nothing is sent or downloaded.
  The dark version stays dark all day, one step deeper at night.
- **Five sets, each with a day, evening, night and midnight picture**: Arc
  (default), Halo, Clouds, and two new original ones, **Dunes** and **Silk**.
  Choose in *Configure Desktop and Wallpaper*, or install with
  `--wallpaper dunes`. You can also set your own hours or keep one moment.
  Every picture is in Plasma's own list too, as a fixed wallpaper.
- **Rounded screen corners**, an option of the same page (`--screen-corners`).
- An update keeps the wallpaper you chose, one per screen, instead of putting
  Arc back. Arc and Arc Night set by an older Lunaria become dynamic.
- Three times as many wallpapers in a third less space: they are JPEG now.

### Loading, login, lock and logout screens
- **A Lunaria logout screen**: Sleep, Restart, Shut down and Log out are round glass buttons over the darkened desktop, with a ring that counts the seconds down. It replaces KDE's own screen, which still opens if the Lunaria one fails.
- Lock screen: battery and network in the top right corner, a power menu and a keyboard layout menu in the bottom corners, and a dark disc that opens on the desktop when you unlock.
- Loading, lock, login and logout screens now share the same pieces: frosted glass, password field, user picture and round buttons.
- The loading screen is a flat cyan to blue disc over the blurred wallpaper of your variant.
- The lock screen shows its texts in your language, taken from KDE's translations.
- Login screen (SDDM): users, sessions and keyboard layouts are in one menu, bottom left; power is bottom right.

### Languages
- **Lunaria speaks French.** On a system in French, Lunaria Settings, the control
  center, the clock and its calendar, the timer, the notifications, the launcher,
  the weather, the wallpapers, and the names of the widgets are in French. The
  "Text" clock of the lock and login screens tells the time in French too
  ("seize heures trente-deux"). Lunaria follows the language of Plasma; other
  languages can be added with one file each.
- The launcher speaks French, Spanish, German, Italian and Portuguese.
- The launcher follows the language of Plasma and no longer the region: an
  English system with French dates has an English launcher.
- Outside English, the "One" clock writes the day before the month.

### Fixed
- **One highlight per button in the bar.** An open popup lit up two backgrounds,
  one of them off centre, behind the bell, the music pill and the status pill.
  Only the button itself lights up now, and the clock has the same pill.
- **Uninstalling gives your old desktop back completely.** Plasma could write its
  settings again while the old ones were being restored: two bars on top of each
  other, one of them with broken widgets. The fonts, the blur strength and the
  window effects of KDE also come back when you had not changed them yourself.
- **Uninstalling after an update.** `uninstall.sh` restored the settings saved by
  the last install, which were Lunaria's own after an update: the bar kept
  widgets that were gone. It now restores the settings from before Lunaria.
- **Black desktop without a bar after a reinstall.** Installing Lunaria again in
  a running session could leave a black desktop until the next login: the layout
  gave Plasma a wallpaper path that does not exist, and Plasma waits for the
  wallpaper before it shows the bar.
- An installation no longer stops halfway when Plasma takes long to restart.
- Changing the launcher logo could leave the desktop without a bar for the same
  reason.
- **Apps keep the Lunaria style when you switch between light and dark**, from
  System Settings, with the automatic day/night mode or with
  `plasma-apply-lookandfeel`. They went back to the square Breeze style; now
  they change to the other Lunaria version, open windows included.
- System Settings, Discover and System Monitor wrote the selected row of their
  sidebar in white on pale blue with recent versions of KDE Frameworks.
- **Readable text everywhere:** text has a contrast of at least 4.5:1 on its
  background in the app style and the color schemes. Links, warnings, errors
  and secondary text are a little darker in light mode, and the blue behind
  white text is slightly deeper.
- A thin strip or a ghost of the text could stay between the bar and a popup that
  had just closed.
- The square corners of the content no longer cover the round corners of the frame.
- Windows that change their size while they open no longer leave blurred pieces
  on the desktop.
- Dark mode no longer has flat grey buttons.
- Disabled text in Plasma popups is readable on the dark glass.
- The lock screen sometimes showed the light wallpaper instead of Arc Night.
- After a wrong password, a password typed too soon is kept and sent when the screen locker accepts it.
- The password field of the lock and login screens opens again by itself if no answer comes within 20 seconds.
- A frozen battery or network service can no longer block the password field: their icons only appear once the service has answered.
- Under X11, Qt's virtual keyboard no longer covers the password field of the lock screen; it opens when the field is touched.
- The launcher's row of categories cut its last pill when they did not all fit:
  it now fades out on the side where there are more, and follows the wheel and
  the keyboard.
- Weather: "Try again" was white on white in light mode.
- Weather and "Do not disturb" wrote the names of the days in English in every
  language.
- The world clocks could be one minute off ("−4 h 59" instead of "−5 h").
- Volume, microphone and brightness icons looked incomplete in GTK apps.
- Updating no longer puts the default logo back in the launcher.
- Updating without `--union` no longer goes back to Kvantum.
- `--no-download` keeps the DM Sans font and the Bibata cursor when they are
  already installed.
- Uninstalling also removes the Kvantum setting that pointed to Lunaria.
- Uninstalling no longer leaves the automatic day/night mode set to the
  Lunaria themes it has just removed.

### Known limits
- **Tried on one real computer only.** The bar, the notifications, the timer
  sound, the lock screen and Alt+Tab work there. Everything else was tested in
  complete Plasma sessions without a graphics card: 6.6 (Ubuntu 26.04), 6.8
  (Fedora 45 and Arch) and 6.3 (Debian 13), at 100, 125 and 150 %, with one and
  two screens. There, Wi-Fi, Bluetooth, batteries, brightness keys, sleep and
  SDDM were simulated or only read in the code.
- The check for new releases was only tried against a stand-in for GitHub: a real
  one needs a release newer than the installed one.
- The lock, logout and login screens were also checked against the files of
  Plasma 6.0 to 6.8. On Plasma 6.0 the lock screen stays KDE's own.
- Dolphin 26.12 draws its files up to the edges of the window: the rounded card
  only shows in older versions.
- The title of a very narrow window, such as a small question, can be cut on both
  sides: the decoration engine of KDE cannot shorten it.
- Dialogs inside System Settings and Discover keep KDE's small corners.
- `--union` needs Plasma 6.8 and is experimental: windows are opaque with it.
- The installer writes its messages in English, and world clocks show the name of
  the time zone.
- Colours of folders, app icons and Konsole do not follow the accent colour.

### How to get it
- **Update**: run the one-line installer again and choose "Update", then log out
  and back in. Your pinned apps, wallpaper and options are kept, and your
  settings are backed up first.
- **Go back to 1.8.5**: uninstall, then install that version:

  ```bash
  curl -fsSL https://raw.githubusercontent.com/noamroger/LunariaKde/main/get.sh | bash -s -- --uninstall
  curl -fsSL https://raw.githubusercontent.com/noamroger/LunariaKde/main/get.sh | bash -s -- --version v1.8.5
  ```

### For developers
- `tools/qml/OwnHighlight.qml` hides Plasma's own tile behind a widget that draws
  its highlight itself.
- `testenv.sh start NAME --scale 1.25` runs a Wayland session at that scale, and
  `testenv.sh shot` also takes System Monitor, Discover, Okular, KCalc, KRunner,
  the file dialog and a message box.
- `apps/` holds the layouts ([how](https://github.com/noamroger/LunariaKde/blob/main/apps/README.md)). Toolbars, shortcuts and
  settings that the user changed are never replaced, and uninstalling puts the
  previous ones back.
- `tools/check-contrast.py` also checks the editor themes.
- The Kvantum style is generated by `tools/lunaria/kvantum.py` from the tokens.
  Do not edit `kvantum/` by hand.
- `tools/check-contrast.py` now asks for 4.5:1 and also checks the color schemes.
- `plasmoids/org.lunaria.clock/`, with the timer in `contents/ui/timer/`: one
  object shared by the whole desktop. The Activity Bar loads its pill from there.
- `tools/testenv/testenv.sh start NAME --hardware` simulates Wi-Fi, Bluetooth, a
  battery, screens, sound outputs and a phone.
- `Pill.qml` has a `scrolled` signal, and its content can take its own clicks.
- `wallpaper-plugin/org.lunaria.dynamic/` is the plugin. `sun.js` decides which
  picture to show and `tools/check-sun.js` tests it.
- A new set is one drawing function in `SETS` of `tools/lunaria/wallpapers.py`,
  then `tools/render-wallpapers.sh NAME`.
- `tools/lunaria/gtk.py` writes `gtk/` and `firefox/` from the tokens and the
  styles of `tools/templates/gtk/`.
- The test session has a desktop portal and restarts kded at login, so the dark
  mode of libadwaita can be tested. `testenv.sh shot NAME PREFIX gtk` takes
  pictures of the GTK apps.
- `tools/qml/ResultRow.qml` and `FieldBackground.qml` are shared by Index and
  KRunner.
- KRunner has no theme: `krunner/lunaria-krunner.sh` makes a copy of Plasma's
  `org.kde.milou` module at each login, with our `ResultDelegate.qml`, and only
  KRunner looks for it there. If the module of another Plasma version does not
  look as expected, KRunner keeps its stock results.
- `tools/check-accents.sh` (in CI) checks the contrast of the whole theme with
  light, dark and vivid accents.
- `settings/` holds the app (`org.lunaria.settings`), `lunaria-settings.sh`, which
  also works in a terminal, and `look.sh`, which writes the accent, transparency
  and density in the installed files. Their colours come from
  `tools/lunaria/settings.py`.
- Modules have a new hook, `NN_recall`, and `remember VARIABLE` keeps an option
  from one update to the next ([how](https://github.com/noamroger/LunariaKde/blob/main/install.d/README.md)).
- Durations are in `DURATION` in `tools/lunaria/tokens.py`. `Theme.duration...` already follows KDE's speed: never multiply it. `Theme.still` is for the `running` of endless animations.
- `tools/lunaria/motion.py` writes the durations in the KWin effects and in the installer. `node tools/check-effects.js` plays every effect without KWin.
- `shell/contents/osd` replaces the QML module `org.kde.plasma.workspace.osd`:
  through `QML_IMPORT_PATH` (Plasma 6.4 and newer), or in the copy of the shell
  package (6.3 and older).
- `tools/testenv/notifications.sh` checks in a test session that no
  notification is lost or shown twice, including when Plasma restarts.
- `testenv.sh` takes another image with `IMAGE=name`.
- `tools/lunaria/plasma_controls.py` draws the widget SVGs, and
  `tools/lunaria/edit_mode.py` writes the patches of the shell's `explorer`,
  `configuration` and edit mode files. A patch that finds nothing to change on
  another Plasma version leaves the stock file as it is.
- `tools/qml/session/` holds the components of the session screens. `tools/generate.py` copies them to the lock screen, the SDDM theme and the logout screen of both global themes.
- `tools/lunaria/symbols.py` lists which glyph answers to which icon name. The
  glyphs come from [Phosphor Icons](https://phosphoricons.com) (MIT);
  `tools/icon-src/update.py` copies the ones in use.
- `icon-theme/link-fallbacks.sh` is about fifteen times faster.
- `translations/<language>.po` holds the texts of a language, collected by
  `tools/translations.py` ([how](https://github.com/noamroger/LunariaKde/blob/main/docs/TRANSLATIONS.md)). `testenv.sh start NAME
  --lang fr` runs the test session in another language.
- `tools/lunaria/union.py` generates `union/lunaria/` from the tokens and from a
  copy of Breeze's own Union style. How to update and test it:
  `tools/union-src/README.md`.
- `kwin-tabbox/lunaria_switcher`: `main.qml` opens `Switcher.qml`, or the plain
  `Simple.qml` if the former does not load on this Plasma version. Without the
  package KWin uses its own thumbnail grid.
- `kwin-scripts/lunaria_desktop_osd` replaces KWin's `desktopchangeosd`.
- `WindowPreviews.qml` in `org.lunaria.separator` rearranges the task manager's
  previews at runtime, and leaves them alone when it does not recognise them.
- New installer module `41-switcher.sh`.
- The test session reads `~/.config/kdedefaults`, as a real login does, and
  `testenv.sh switch NAME` checks a light/dark switch and back.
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

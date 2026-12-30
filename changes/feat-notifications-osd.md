### Added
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
- `install.sh --no-notifications` keeps Plasma's popups and indicators.

### Changed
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

### For developers
- `shell/contents/osd` replaces the QML module `org.kde.plasma.workspace.osd`:
  through `QML_IMPORT_PATH` (Plasma 6.4 and newer), or in the copy of the shell
  package (6.3 and older).
- `tools/testenv/notifications.sh` checks in a test session that no
  notification is lost or shown twice, including when Plasma restarts.
- `testenv.sh` takes another image with `IMAGE=name`.

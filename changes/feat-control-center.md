### Added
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

### Changed
- **Background apps moved into the status pill.** Their icons sit next to the
  network and the battery, and in the control center, with the same clicks and
  menus. Plasma's own tray and its arrow are hidden. The tray comes back while
  you edit the panel, or for good in the settings of the Lunaria Activity Bar.

### For developers
- `tools/testenv/testenv.sh start NAME --hardware` simulates Wi-Fi, Bluetooth, a
  battery, screens, sound outputs and a phone.
- `Pill.qml` has a `scrolled` signal, and its content can take its own clicks.

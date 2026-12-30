### Added
- **A Lunaria logout screen**: Sleep, Restart, Shut down and Log out are round glass buttons over the darkened desktop, with a ring that counts the seconds down. It replaces KDE's own screen, which still opens if the Lunaria one fails.
- Lock screen: battery and network in the top right corner, a power menu and a keyboard layout menu in the bottom corners, and a dark disc that opens on the desktop when you unlock.

### Changed
- Loading, lock, login and logout screens now share the same pieces: frosted glass, password field, user picture and round buttons.
- The loading screen is a flat cyan to blue disc over the blurred wallpaper of your variant.
- The lock screen shows its texts in your language, taken from KDE's translations.
- Login screen (SDDM): users, sessions and keyboard layouts are in one menu, bottom left; power is bottom right.

### Fixed
- The lock screen sometimes showed the light wallpaper instead of Arc Night.
- After a wrong password, a password typed too soon is kept and sent when the screen locker accepts it.

### For developers
- `tools/qml/session/` holds the components of the session screens. `tools/generate.py` copies them to the lock screen, the SDDM theme and the logout screen of both global themes.

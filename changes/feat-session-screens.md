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
- The password field of the lock and login screens opens again by itself if no answer comes within 20 seconds.
- A frozen battery or network service can no longer block the password field: their icons only appear once the service has answered.
- Under X11, Qt's virtual keyboard no longer covers the password field of the lock screen; it opens when the field is touched.
- The lock, logout and login screens were checked against the files of Plasma 6.0 to 6.8. On Plasma 6.0 the lock screen stays KDE's own.

### For developers
- `tools/qml/session/` holds the components of the session screens. `tools/generate.py` copies them to the lock screen, the SDDM theme and the logout screen of both global themes.

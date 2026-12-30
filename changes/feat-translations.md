### Added
- **Lunaria speaks French.** On a system in French, Lunaria Settings, the control
  center, the clock and its calendar, the timer, the notifications, the launcher,
  the weather, the wallpapers, and the names of the widgets are in French. The
  "Text" clock of the lock and login screens tells the time in French too
  ("seize heures trente-deux"). Lunaria follows the language of Plasma; other
  languages can be added with one file each.

### Changed
- The launcher follows the language of Plasma and no longer the region: an
  English system with French dates has an English launcher.
- Outside English, the "One" clock writes the day before the month.

### Fixed
- Weather and "Do not disturb" wrote the names of the days in English in every
  language.
- The world clocks could be one minute off ("−4 h 59" instead of "−5 h").
- The launcher's row of categories cut its last pill when they did not all fit:
  it now fades out on the side where there are more, and follows the wheel and
  the keyboard.
- Weather: "Try again" was white on white in light mode.

### For developers
- `translations/<language>.po` holds the texts of a language, collected by
  `tools/translations.py` ([how](docs/TRANSLATIONS.md)). `testenv.sh start NAME
  --lang fr` runs the test session in another language.

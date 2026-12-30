### Added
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

### Changed
- The clock follows the 12 or 24 hour format of your region; Lunaria used to
  force 24 hours. You can still choose one in the settings of the clock.
- The panel shows the time in the style chosen with `set-clock-style.sh`.
- Updating keeps the settings of your clock: calendars, time zones, first day of
  the week, seconds, date format. `--keep-layout` keeps the old clock: add
  "Lunaria Clock" to the bar yourself.

### For developers
- `plasmoids/org.lunaria.clock/`, with the timer in `contents/ui/timer/`: one
  object shared by the whole desktop. The Activity Bar loads its pill from there.

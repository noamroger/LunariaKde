### Added
- **Plasma's own widgets are drawn for Lunaria.** Buttons, text field frames,
  check boxes, radio buttons, switches, sliders, scroll bars, progress bars,
  tabs, lists, headers and the calendar no longer use the Breeze drawings: thin
  glass surfaces, round corners, one accent.
- **Desktop widgets on rounded glass.** The calculator, calendar, clipboard and
  the others blur the wallpaper behind them. The analog clock, the notes and the
  timer have new faces.
- **New widget explorer and edit mode.** The explorer floats and shows one card
  per widget. The desktop shrinks to a rounded page with the tool bar as a
  separate bar above it, and the empty space of the panel is a soft tint instead
  of a solid blue block. The panel settings follow the same style.

### Fixed
- Disabled text in Plasma popups is readable on the dark glass.

### For developers
- `tools/lunaria/plasma_controls.py` draws the widget SVGs, and
  `tools/lunaria/edit_mode.py` writes the patches of the shell's `explorer`,
  `configuration` and edit mode files. A patch that finds nothing to change on
  another Plasma version leaves the stock file as it is.

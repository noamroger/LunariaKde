### Fixed
- **One highlight per button in the bar.** An open popup lit up two backgrounds,
  one of them off centre, behind the bell, the music pill and the status pill.
  Only the button itself lights up now, and the clock has the same pill.

### For developers
- `tools/qml/OwnHighlight.qml` hides Plasma's own tile behind a widget that draws
  its highlight itself.

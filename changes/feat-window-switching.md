### Added
- **A new Alt+Tab.** Your windows appear side by side on the same glass as the
  rest of Lunaria, with large live pictures cut to the real shape of each
  window. A blue frame glides from one to the next. The mouse, the arrow keys,
  the close button and a middle click (to close) all work.
- **Desktop indicator.** When you change virtual desktop, a small glass pill
  above the bar shows a map of your desktops and the name of the new one.

### Changed
- **Window previews of the bar.** The picture comes first, larger and with
  rounded corners; the title and the close button are below it.

### For developers
- `kwin-tabbox/lunaria_switcher`: `main.qml` opens `Switcher.qml`, or the plain
  `Simple.qml` if the former does not load on this Plasma version. Without the
  package KWin uses its own thumbnail grid.
- `kwin-scripts/lunaria_desktop_osd` replaces KWin's `desktopchangeosd`.
- `WindowPreviews.qml` in `org.lunaria.separator` rearranges the task manager's
  previews at runtime, and leaves them alone when it does not recognise them.
- New installer module `41-switcher.sh`.

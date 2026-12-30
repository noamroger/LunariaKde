### Added
- **KDE apps laid out as in LunariaOS.** Short toolbars of icons, grouped in
  pills, in Dolphin (back and forward, then search, view, sort and menu),
  Gwenview, Okular, Ark, Kate and KWrite. The menus of Kate and Okular move to a
  button at the end of the toolbar; Ctrl+M shows the menu bar again.
- **Konsole has pill tabs and a "+" button** instead of a toolbar. Its menu is in
  a right click.
- **Lunaria colours for code** in Kate, KWrite and the other editors of KDE,
  light and dark. They follow the color scheme by themselves, unless you chose a
  theme in the editor.
- `--no-app-layouts` keeps the toolbars and menus of the apps as they are.

### Changed
- Dolphin hides its status bar, which covered the corner of the files card. It
  comes back in the menu, under Show Status Bar.

### For developers
- `apps/` holds the layouts ([how](apps/README.md)). Toolbars, shortcuts and
  settings that the user changed are never replaced, and uninstalling puts the
  previous ones back.
- `tools/check-contrast.py` also checks the editor themes.

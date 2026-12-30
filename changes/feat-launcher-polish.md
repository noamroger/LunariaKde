### Added
- **Favorites and recent apps in Index.** The first page starts with your
  favorites, shared with Plasma's other launchers, then the last apps you used.
  Both can be turned off in the settings of the launcher.
- **Right click on an app or a result.** Add it to the favorites, pin it to the
  bar, open one of its recent files or actions, edit it, hide it.
- **Everything from the keyboard.** Arrows, Page Up and Page Down move in the
  apps or results, `Ctrl+Tab` changes category, the Menu key (or `Shift+F10`)
  opens the menu of the selected app, `Tab` goes to the pills and the buttons.
  Typing always searches.

### Changed
- **LunariaOS categories.** Productivity, Developing, Multimedia, Games, Social,
  Internet, Education and System replace the menus of the distribution. Empty
  ones stay hidden.
- **Grouped search results.** The best match is a larger card, the others are
  sorted under the name of their kind, in Index as in KRunner.
- **KRunner looks like Index.** Wide glass field, no more empty column on the
  left, one row design for both.
- The launcher speaks French, Spanish, German, Italian and Portuguese.

### For developers
- `tools/qml/ResultRow.qml` and `FieldBackground.qml` are shared by Index and
  KRunner.
- KRunner has no theme: `krunner/lunaria-krunner.sh` makes a copy of Plasma's
  `org.kde.milou` module at each login, with our `ResultDelegate.qml`, and only
  KRunner looks for it there. If the module of another Plasma version does not
  look as expected, KRunner keeps its stock results.

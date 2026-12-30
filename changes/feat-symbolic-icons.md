### Added
- **One set of monochrome icons.** Toolbars, menus, sidebars, settings, the
  system tray and the state icons share thick, rounded symbols that follow the
  text colour, in light and dark. GTK apps get the same ones.
- **A common shape for settings, widgets and system tools.** At large sizes (the
  widget list, the launcher) they are a white rounded tile with a coloured
  symbol, instead of icons from several packs. Brand icons such as Firefox keep
  their own look.
- Folders in ten more colours, and new icons for message boxes.

### Changed
- Folders are brighter, without a grey outline, with a white symbol.
- The WhiteSur icon pack is no longer downloaded or used. `--no-icons` still
  installs it instead of the Lunaria icons. Papirus is no longer installed
  either; packs already on the computer stay there.

### Fixed
- Volume, microphone and brightness icons looked incomplete in GTK apps.

### For developers
- `tools/lunaria/symbols.py` lists which glyph answers to which icon name. The
  glyphs come from [Phosphor Icons](https://phosphoricons.com) (MIT);
  `tools/icon-src/update.py` copies the ones in use.
- `icon-theme/link-fallbacks.sh` is about fifteen times faster.

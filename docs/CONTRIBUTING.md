# Working on Lunaria

Several branches change the theme at the same time. These rules keep each one in
its own files.

## Branches

- Start from an up-to-date `main`, in a branch `feat/...`, `fix/...` or
  `refactor/...`. It holds its own commits and `main`, nothing else: never merge
  `dev` into it, or it would carry the unfinished work of others to `main`.
- To try it with the rest, merge the branch into `dev` and resolve the conflicts
  in that merge commit. Do not merge generated files by hand: merge their
  sources, run `python3 tools/generate.py`, and commit the result there.
- Branches reach `main` one at a time, once reviewed.
- One subject per commit, in English.
- Leave `VERSION`, `CHANGELOG.md` and `README.md` to the release branch. Describe
  your change in `changes/<type>-<name>.md` ([how](../changes/README.md)).

## Where things go

| To change | Edit | Never edit |
|---|---|---|
| What is installed, options, packages, backups | your module `install.d/NN-name.sh` ([how](../install.d/README.md)) | `install.sh`, `uninstall.sh`, another module |
| A colour, radius, spacing or duration | `tools/lunaria/tokens.py` | a value copied into a widget or an SVG |
| Colour schemes, window frames, Plasma style | the generator in `tools/lunaria/` | the generated files |
| A component used by several widgets | `tools/qml/` | the `lunaria/` folders, which are copies |
| A translation | `translations/<language>.po`, the `msgstr` lines ([how](TRANSLATIONS.md)) | the `.mo` files, `Name[fr]` in a package |
| The bar | your part in `tools/layout.d/` | the two `*-layout.js` |
| Plasma's lock screen, panel window, widget explorer | `shell/contents/`, preferably a `.sed` patch | |

- A new generator is a file in `tools/lunaria/` with a `generate()` function. No
  list to update.
- In QML, `import "lunaria"` gives `Theme` (`Theme.accent`, `Theme.radiusCard`,
  `Theme.durationHover`...), `GlassCard`, `Pill`, `RoundButton`, `GlassSlider`
  and `GlassSwitch`. The generator puts the folder next to the file.
- Texts are in English in the code, inside `i18n()`. `generate.py` adds them to
  `translations/*.po`. Leave room for longer languages: elide or wrap, never
  a fixed width.
- Add tokens at the end of their group, and do not change the value of an
  existing one without checking everything that uses it.

## Before you push

```bash
python3 tools/generate.py      # then commit what changed
tools/check-modules.sh
tools/changelog.py --check
python3 tools/translations.py --check   # and translate the new texts into French
```

Compare with `main` in the test session ([how](../tools/testenv/README.md)), light
and dark: pictures (`shot`, `compare.py`) and installed files (`snapshot`). Only
what your branch is about may differ. If you touched the installer, also test an
upgrade from the last release, `cycle`, and `uninstall.sh`.

## Repository layout

```
get.sh                     one-line install, update and uninstall
install.sh, uninstall.sh   run the modules of install.d/ (one part of the theme each)
set-*.sh                   launcher logo, clock style, animations
settings/                  Lunaria Settings and the scripts behind it
look-and-feel/             light and dark global themes: bar layout, loading and logout screens
color-schemes/, kvantum/, union/, apps/, konsole/    KDE and Qt apps
gtk/, firefox/             GTK apps and Firefox
aurorae/                   window frames
kwin-effects/, kwin-tabbox/, kwin-scripts/    animations, Alt+Tab, desktop indicator
desktoptheme/              Plasma's own widgets, bar and popups
plasmoids/                 Index, Activity Bar, clock, notifications, weather, separator, spacer
krunner/, shell/           changes to KRunner and to Plasma's shell, applied at each login
lockscreen/, sddm/         lock and login screens
icon-theme/, icons/        icon set and launcher logos
wallpapers/, wallpaper-plugin/    pictures and the dynamic wallpaper
translations/              one .po file per language
changes/                   release notes in progress, one file per branch
tools/                     generators, design tokens, checks, test session
docs/                      contributing, features, translations, pictures
```

## Releases

- `main` = production. Every push to `main` runs the checks, then, if the number in `VERSION` is new, publishes the `vX.Y.Z` release with the `lunaria-kde.tar.gz` archive. The one-line install uses that release.
- `dev` = work in progress. The checks (CI) run on every push, and `get.sh --dev` installs it.
- To ship a version: work on `dev`, bump `VERSION`, run `tools/changelog.py X.Y.Z` to turn `changes/` into its section of `CHANGELOG.md` (it becomes the release notes), then merge `dev` into `main`.
- Colors and shapes live in `tools/lunaria/tokens.py`, the drawings in the generators next to it. After a change, run `python3 tools/generate.py` and commit the generated files (CI checks they are up to date). Wallpaper PNGs are rendered with `tools/render-wallpapers.sh` (needs Node and Playwright).

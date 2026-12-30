# Breeze's Union style

`breeze/` is an unmodified copy of the CSS of Union's own Breeze style, version
6.8.4 (BSD-2-Clause, see `breeze/LICENSE`). `tools/lunaria/union.py` builds
`union/lunaria/` from it and from the design tokens.

## Updating it

Union is still in development: a new Plasma version can add controls that this
copy does not know, which then get no style at all.

1. Copy `/usr/share/union/styles/breeze/contents/css/*.css` from the new version
   over `breeze/`, and change the version here, in `breeze/LICENSE` and in
   `BREEZE` (`tools/lunaria/union.py`).
2. Raise `VERSION` in `union.py` and run `python3 tools/generate.py union`. It
   stops if a variable that Lunaria changes is gone, or if a variable is used
   before it is defined.
3. Compare the tabs with `breeze/tabs.css`: Lunaria replaces that file.
4. Look at real apps, light and dark, below.

## Trying it

```bash
union-styletool install union/lunaria          # then: update --force union/lunaria
UNION_STYLE_NAME=lunaria dolphin -style Union  # one app only
```

The parser gives its errors only here (package cxx-rust-cssparser):

```bash
cxx-rust-cssparser-parse --import /usr/share/union/css/defaults/default.css \
  union/lunaria/contents/css/style.css
```

`union-ruleinspector --style lunaria --type button --state hovered` shows which
rules reach a control.

The Docker test session has Plasma 6.6, without Union. Plasma 6.8 can be run
from the binaries of nixpkgs (cache.nixos.org). KWin 6.8 needs a graphics
device: without one, use a compositor such as sway with
`WLR_BACKENDS=headless WLR_RENDERER=pixman` and take the pictures with grim.

## Limits of Union 6.8.4

- No state or class for the default button of a dialog.
- Check boxes in the lists of Qt Widgets apps have 16 px and no gap before the
  text, whatever the CSS says; Breeze has the same.
- `union-styletool install` fails on a `.unionstyle` archive that it packaged
  itself, Breeze included. Installing from a folder works.

# shellcheck shell=bash
# The Lunaria style for Union, the CSS style engine of Plasma 6.8 and later. It
# is still in development at KDE, so Kvantum (30-app-style.sh) stays the
# default and Union is only used with --union.
UNION=0
add_flag --union UNION 1 "experimental, Plasma 6.8+: Union app style instead of Kvantum"
remember UNION

# union-styletool comes with Union. It draws nothing: no screen needed.
_union_tool() { QT_QPA_PLATFORM=offscreen union-styletool "$@" </dev/null >/dev/null 2>&1; }

_union_installed() { [ -f "$DATA/union/styles/lunaria/metadata.json" ]; }

# installed by a version that did not remember --union
union_recall() {
  if _union_installed; then UNION=1; fi
}

union_files() {
  if [ "$UNION" = 0 ]; then return; fi
  if ! have union-styletool; then
    warn "Union is not installed (it comes with Plasma 6.8 and later): Kvantum is used instead."
    UNION=0
  # "install" refuses a style that is there, "update" one that is not
  elif ! { if _union_installed; then _union_tool update --force "$HERE/union/lunaria"
           else _union_tool install "$HERE/union/lunaria"; fi; }; then
    warn "union-styletool could not install the Lunaria style: Kvantum is used instead."
    UNION=0
  fi
  if [ "$UNION" = 1 ]; then
    # A light/dark switch takes the app style from the global themes. These are
    # the copies that 05-global-theme.sh has just made.
    sed -i 's/^widgetStyle=.*/widgetStyle=Union/' "$DATA"/plasma/look-and-feel/org.lunaria.desktop*/contents/defaults
  fi
}

union_apply() {
  if [ "$UNION" = 1 ]; then
    # replaces the Kvantum setting of 30-app-style.sh, the only shared key
    k --file kdeglobals --group KDE --key widgetStyle Union
    k --file kdeglobals --group KDE --key unionStyle lunaria
  else
    _union_clear   # --no-union: back to Kvantum
  fi
}

# removes the style, and the setting that points to it
_union_clear() {
  if _union_installed; then
    if ! have union-styletool || ! _union_tool uninstall lunaria; then rm -rf "$DATA/union/styles/lunaria"; fi
  fi
  if [ "$(kread --file kdeglobals --group KDE --key unionStyle)" = lunaria ]; then
    k --file kdeglobals --group KDE --key unionStyle --delete
  fi
}

union_remove() {
  # no kdeglobals in the backup: the user had the default app style
  if [ "$(kread --file kdeglobals --group KDE --key unionStyle)" = lunaria ] && ! in_backup kdeglobals; then
    k --file kdeglobals --group KDE --key widgetStyle Breeze
  fi
  _union_clear
}

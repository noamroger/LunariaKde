# shellcheck shell=bash
# Alt+Tab (kwin-tabbox/) and the virtual desktop indicator (kwin-scripts/).
# The previews of the task bar are in plasmoids/org.lunaria.separator.
SWITCHER=lunaria_switcher
DESKTOP_OSD=lunaria_desktop_osd

SWITCHER_KEPT=("" "")        # the user's own choice, for TabBox and TabBoxAlternative
DESKTOP_OSD_ON=true

# Already installed: another switcher was chosen in System Settings, and the
# indicator may be off. Read now: the global theme resets these settings.
_switcher_read() {
  local i=0 group name
  if [ "$KEEP" = 0 ] || [ ! -d "$DATA/kwin/tabbox/$SWITCHER" ]; then return 0; fi
  for group in TabBox TabBoxAlternative; do
    name="$(kread --file kwinrc --group "$group" --key LayoutName)"
    if [ "$name" != "$SWITCHER" ]; then SWITCHER_KEPT[i]="$name"; fi
    i=$((i + 1))
  done
  if [ "$(kread --file kwinrc --group Plugins --key "${DESKTOP_OSD}Enabled")" = false ]; then DESKTOP_OSD_ON=false; fi
}
# _switcher_in_themes NAME: what a light/dark switch puts in place, in the
# installed copies of the global themes
_switcher_in_themes() {
  sed -i "/^\[kwinrc\]\[WindowSwitcher\]/,/^LayoutName=/s/^LayoutName=.*/LayoutName=$1/" \
    "$DATA"/plasma/look-and-feel/org.lunaria.desktop*/contents/defaults
}

switcher_files() {
  _switcher_read
  if [ -n "${SWITCHER_KEPT[0]}" ]; then _switcher_in_themes "${SWITCHER_KEPT[0]}"; fi
  # every Plasma 6 reads these two folders, also those with kwin-x11/ and kwin-wayland/
  copy_dirs "$HERE/kwin-tabbox" "$DATA/kwin/tabbox"
  copy_dirs "$HERE/kwin-scripts" "$DATA/kwin/scripts"
}

switcher_apply() {
  local group i=0
  # TabBoxAlternative: the second shortcut one can set in System Settings.
  # When the layout is missing, KWin uses its own thumbnail grid.
  for group in TabBox TabBoxAlternative; do
    k --file kwinrc --group "$group" --key LayoutName "${SWITCHER_KEPT[i]:-$SWITCHER}"
    i=$((i + 1))
  done
  k --file kwinrc --group Plugins --key "${DESKTOP_OSD}Enabled" "$DESKTOP_OSD_ON"
  # KWin's own indicator would show as well
  if [ "$(kread --file kwinrc --group Plugins --key desktopchangeosdEnabled)" = true ]; then
    k --file kwinrc --group Plugins --key desktopchangeosdEnabled false
  fi
}

switcher_remove() {
  local group applied="${XDG_CONFIG_HOME:-$HOME/.config}/kdedefaults/kwinrc"
  # the copy Plasma made of the global theme's settings
  if [ "$(kread --file "$applied" --group TabBox --key LayoutName)" = "$SWITCHER" ]; then
    k --file "$applied" --group TabBox --key LayoutName --delete
  fi
  for group in TabBox TabBoxAlternative; do
    if [ "$(kread --file kwinrc --group "$group" --key LayoutName)" = "$SWITCHER" ]; then
      k --file kwinrc --group "$group" --key LayoutName --delete
    fi
  done
  k --file kwinrc --group Plugins --key "${DESKTOP_OSD}Enabled" --delete
  rm -rf "$DATA/kwin/tabbox/$SWITCHER" "$DATA/kwin/scripts/$DESKTOP_OSD"
}

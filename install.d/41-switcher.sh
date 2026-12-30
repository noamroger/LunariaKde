# shellcheck shell=bash
# Alt+Tab (kwin-tabbox/) and the virtual desktop indicator (kwin-scripts/).
# The previews of the task bar are in plasmoids/org.lunaria.separator.
SWITCHER=lunaria_switcher
DESKTOP_OSD=lunaria_desktop_osd

switcher_files() {
  # every Plasma 6 reads these two folders, also those with kwin-x11/ and kwin-wayland/
  copy_dirs "$HERE/kwin-tabbox" "$DATA/kwin/tabbox"
  copy_dirs "$HERE/kwin-scripts" "$DATA/kwin/scripts"
}

switcher_apply() {
  local group
  # TabBoxAlternative: the second shortcut one can set in System Settings.
  # When the layout is missing, KWin uses its own thumbnail grid.
  for group in TabBox TabBoxAlternative; do
    k --file kwinrc --group "$group" --key LayoutName "$SWITCHER"
  done
  k --file kwinrc --group Plugins --key "${DESKTOP_OSD}Enabled" true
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

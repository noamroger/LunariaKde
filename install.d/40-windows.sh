# shellcheck shell=bash
# Window decoration (Aurorae): frame, title bar and buttons.
packages apt kwin-style-aurorae
packages dnf aurorae
packages pacman aurorae
packages zypper aurorae

windows_files() {
  copy_dirs "$HERE/aurorae" "$DATA/aurorae/themes"
}

windows_apply() {
  # monochrome buttons on the right (minimize, maximize, close)
  k --file kwinrc --group org.kde.kdecoration2 --key library org.kde.kwin.aurorae
  k --file kwinrc --group org.kde.kdecoration2 --key theme "__aurorae__svg__$(by_variant Lunaria LunariaDark)"
  # the spacer (_) on the left balances the buttons on the right: it centres the title
  k --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnLeft "_"
  k --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnRight "IAX"
  # VeryLarge: the only size with borders of 8 px and 12 px at the bottom, which keep the
  # square corners of the content inside the round rim. Maximized windows have no border.
  k --file kwinrc --group org.kde.kdecoration2 --key BorderSize VeryLarge
  k --file kwinrc --group org.kde.kdecoration2 --key BorderSizeAuto false
  # titles as in LunariaOS: larger than the text of the apps, and not bold
  k --file kdeglobals --group WM --key activeFont "$(font_value "$UI_FONT" 12 400)"
  has_lib 'plugins/org.kde.kdecoration*/*aurorae' || warn "The Aurorae decoration engine is missing: windows keep Breeze buttons. Install the 'aurorae' / 'kwin-style-aurorae' package."
}

windows_remove() {
  local key
  if ! in_backup kwinrc; then
    k --file kwinrc --group org.kde.kdecoration2 --key library org.kde.breeze
    k --file kwinrc --group org.kde.kdecoration2 --key theme Breeze
    for key in ButtonsOnLeft ButtonsOnRight BorderSize BorderSizeAuto; do
      k --file kwinrc --group org.kde.kdecoration2 --key "$key" --delete
    done
  fi
  if ! in_backup kdeglobals; then
    k --file kdeglobals --group WM --key activeFont --delete
  fi
  rm -rf "$DATA/aurorae/themes/Lunaria" "$DATA/aurorae/themes/LunariaDark"
}

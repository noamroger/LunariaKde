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
  k --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnLeft ""
  k --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnRight "IAX"
  # Normal, not None: Aurorae only draws the bottom of the frame (round corners and
  # light rim) when windows have a border. Maximized windows have none either way.
  k --file kwinrc --group org.kde.kdecoration2 --key BorderSize Normal
  k --file kwinrc --group org.kde.kdecoration2 --key BorderSizeAuto false
  has_lib 'plugins/org.kde.kdecoration*/*aurorae' || warn "The Aurorae decoration engine is missing: windows keep Breeze buttons. Install the 'aurorae' / 'kwin-style-aurorae' package."
}

windows_remove() {
  if [ -z "$BACKUP" ]; then
    k --file kwinrc --group org.kde.kdecoration2 --key library org.kde.breeze
    k --file kwinrc --group org.kde.kdecoration2 --key theme Breeze
  fi
  rm -rf "$DATA/aurorae/themes/Lunaria" "$DATA/aurorae/themes/LunariaDark"
}

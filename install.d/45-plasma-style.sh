# shellcheck shell=bash
# Plasma style: the drawings of the bar, popups and widget controls.

plasma_style_files() {
  copy_dirs "$HERE/desktoptheme" "$DATA/plasma/desktoptheme"
}

plasma_style_apply() {
  plasma-apply-desktoptheme lunaria >/dev/null 2>&1 || true
}

plasma_style_remove() {
  rm -rf "$DATA/plasma/desktoptheme/lunaria"
}

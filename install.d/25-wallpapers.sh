# shellcheck shell=bash
# Wallpapers, and the one shown on the desktop.

wallpapers_files() {
  copy_dirs "$HERE/wallpapers" "$DATA/wallpapers"
}

wallpapers_apply() {
  if have plasma-apply-wallpaperimage; then
    plasma-apply-wallpaperimage "$DATA/wallpapers/$(by_variant LunariaArc LunariaArcNight)" >/dev/null 2>&1 || true
  fi
}

wallpapers_remove() {
  rm -rf "$DATA"/wallpapers/Lunaria*
}

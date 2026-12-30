# shellcheck shell=bash
# KWin effects: Lunaria open/close and minimize animations, blur, popups.

effects_files() {
  local dir
  # Plasma 6.6+ splits X11 and Wayland data folders, older versions use kwin/
  for dir in kwin kwin-wayland kwin-x11; do
    copy_dirs "$HERE/kwin-effects" "$DATA/$dir/effects"
  done
}

effects_apply() {
  local name
  for name in lunaria_open lunaria_minimize blur contrast fadingpopups slidingpopups \
              maximize dimscreen slide overview; do
    k --file kwinrc --group Plugins --key "${name}Enabled" true
  done
  for name in scale glide squash magiclamp; do
    k --file kwinrc --group Plugins --key "${name}Enabled" false
  done
  k --file kwinrc --group Effect-blur --key BlurStrength 13
  k --file kwinrc --group Effect-blur --key NoiseStrength 2
  k --file kwinrc --group Effect-slide --key HorizontalGap 48
  k --file kwinrc --group Effect-slide --key SlideBackground false
  k --file kdeglobals --group KDE --key AnimationDurationFactor 1
}

effects_remove() {
  # the Lunaria effects off, the default ones back on
  k --file kwinrc --group Plugins --key lunaria_openEnabled false
  k --file kwinrc --group Plugins --key lunaria_minimizeEnabled false
  k --file kwinrc --group Plugins --key scaleEnabled true
  k --file kwinrc --group Plugins --key magiclampEnabled true
  rm -rf "$DATA"/kwin*/effects/lunaria_*
}

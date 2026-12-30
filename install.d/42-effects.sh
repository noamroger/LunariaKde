# shellcheck shell=bash
# KWin effects: the Lunaria animations (windows, menus, minimize, maximize),
# blur, popups of the bar, desktops.
# The speed is the one of System Settings (Animation speed): never set it here.

# >>> motion tokens, written by tools/lunaria/motion.py: do not edit
EFFECTS_POPUP_IN=360
EFFECTS_POPUP_OUT=200
# <<<
MOTION=""
add_flag --reduce-motion MOTION reduced "fades only: windows, menus and widgets do not move"
add_flag --full-motion MOTION full "all the animations (default; kept at the next update)"

effects_files() {
  local dir
  # Plasma 6.6+ splits X11 and Wayland data folders, older versions use kwin/
  for dir in kwin kwin-wayland kwin-x11; do
    copy_dirs "$HERE/kwin-effects" "$DATA/$dir/effects"
  done
}

effects_apply() {
  local name
  # slidingpopups, slide and fadedesktop: see set-motion.sh
  for name in lunaria_open lunaria_minimize lunaria_popups lunaria_resize blur contrast dimscreen overview; do
    k --file kwinrc --group Plugins --key "${name}Enabled" true
  done
  # replaced by the ones above (slidingnotifications: Plasma 6.8, the Lunaria
  # notifications slide in by themselves)
  for name in scale glide squash magiclamp fadingpopups maximize fullscreen slidingnotifications; do
    k --file kwinrc --group Plugins --key "${name}Enabled" false
  done
  k --file kwinrc --group Effect-blur --key BlurStrength 13
  k --file kwinrc --group Effect-blur --key NoiseStrength 2
  k --file kwinrc --group Effect-slide --key HorizontalGap 48
  k --file kwinrc --group Effect-slide --key SlideBackground false
  # KWin multiplies these by the animation speed
  k --file kwinrc --group Effect-slidingpopups --key SlideInTime "$EFFECTS_POPUP_IN"
  k --file kwinrc --group Effect-slidingpopups --key SlideOutTime "$EFFECTS_POPUP_OUT"
}

effects_finish() {
  # without an option, the choice made before is kept
  "$HERE/set-motion.sh" "${MOTION:-saved}" >/dev/null || warn "The kind of animations was not changed."
}

effects_remove() {
  local name
  for name in lunaria_open lunaria_minimize lunaria_popups lunaria_resize; do
    k --file kwinrc --group Plugins --key "${name}Enabled" --delete
    if [ -n "$QDBUS" ]; then "$QDBUS" org.kde.KWin /Effects unloadEffect "$name" >/dev/null 2>&1 || true; fi
  done
  # KWin's own choices, unless the backup had some
  if ! in_backup kwinrc; then
    for name in scale glide squash magiclamp fadingpopups maximize fullscreen slidingnotifications \
                slidingpopups slide fadedesktop blur contrast dimscreen overview; do
      k --file kwinrc --group Plugins --key "${name}Enabled" --delete
    done
    for name in blur:BlurStrength blur:NoiseStrength slide:HorizontalGap slide:SlideBackground \
                slidingpopups:SlideInTime slidingpopups:SlideOutTime; do
      k --file kwinrc --group "Effect-${name%:*}" --key "${name#*:}" --delete
    done
  fi
  rm -rf "$DATA"/kwin*/effects/lunaria_*
}

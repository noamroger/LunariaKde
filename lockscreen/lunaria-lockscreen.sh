# Lunaria lock screen and panel popups (sourced by Plasma at login, from
# ~/.config/plasma-workspace/env/).
#
# Plasma 6 reads the lock screen from the shell package. This copies that
# package to ~/.local/share and puts the Lunaria lock screen in place of the
# stock one. In the copy, a floating panel keeps floating popups (a gap above
# the bar and four round corners) even while a window touches the bar, as in
# desktop mode; stock Plasma glues them to the bar with square corners.
# It is rebuilt at every login
# so it follows Plasma updates, and removed if the Lunaria files are gone.
# It runs in a subshell: nothing here can stop the session from starting.
(
  shell_id=org.kde.plasma.desktop
  data="${XDG_DATA_HOME:-$HOME/.local/share}"
  ours="$data/lunaria-lockscreen"
  dst="$data/plasma/shells/$shell_id"

  # never touch a shell package that we did not create
  if [ -e "$dst" ] && [ ! -e "$dst/.lunaria" ]; then
    exit 0
  fi
  rm -rf "$dst"

  src=""
  for d in $(printf '%s' "${XDG_DATA_DIRS:-/usr/local/share:/usr/share}" | tr ':' ' '); do
    if [ -f "$d/plasma/shells/$shell_id/contents/lockscreen/LockScreen.qml" ]; then
      src="$d/plasma/shells/$shell_id"
      break
    fi
  done
  [ -n "$src" ] && [ -f "$ours/LockScreen.qml" ] || exit 0

  # KPackage refuses files outside the package folder, so these are copies
  mkdir -p "${dst%/*}" || exit 0
  cp -RL "$src" "$dst" || { rm -rf "$dst"; exit 0; }
  cp -f "$ours"/*.qml "$dst/contents/lockscreen/"
  panel="$dst/contents/views/Panel.qml"
  if [ -f "$panel" ]; then
    sed -i 's/floatingApplets = (panel\.floatingApplets \&\& !floating)$/floatingApplets = floating || panel.floatingApplets/' "$panel"
  fi
  touch "$dst/.lunaria"
)

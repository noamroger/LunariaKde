# shellcheck shell=bash
# Changes to Plasma's shell package (lock screen, panel, widget explorer...).
#
# ~/.local/share/lunaria-shell/ holds the files that replace or patch the stock
# ones; lunaria-shell.sh, run by Plasma at each login, puts them on a fresh
# copy of the stock package. shell/ in this repository is copied there first,
# then other modules add theirs with shell_overlay.

SHELL_OVERLAY="$DATA/lunaria-shell"

# shell_overlay <source dir> <folder in the package, e.g. contents/lockscreen>
shell_overlay() {
  mkdir -p "$SHELL_OVERLAY/$2"
  cp -R "$1"/. "$SHELL_OVERLAY/$2/"
}

# until 1.8.5 the lock screen had a script and a folder of its own
remove_old_shell_overlay() {
  rm -f "$CONF/plasma-workspace/env/lunaria-lockscreen.sh"
  rm -rf "$DATA/lunaria-lockscreen"
}

shell_overlay_files() {
  remove_old_shell_overlay
  rm -rf "$SHELL_OVERLAY"
  shell_overlay "$HERE/shell/contents" contents
}

shell_overlay_finish() {
  mkdir -p "$CONF/plasma-workspace/env"
  cp -f "$HERE/shell/lunaria-shell.sh" "$CONF/plasma-workspace/env/"
  # shellcheck source=../shell/lunaria-shell.sh
  . "$CONF/plasma-workspace/env/lunaria-shell.sh"
}

shell_overlay_remove() {
  local pkg="$DATA/plasma/shells/org.kde.plasma.desktop"
  remove_old_shell_overlay
  rm -f "$CONF/plasma-workspace/env/lunaria-shell.sh"
  rm -rf "$SHELL_OVERLAY"
  if [ -e "$pkg/.lunaria" ]; then rm -rf "$pkg"; fi
}

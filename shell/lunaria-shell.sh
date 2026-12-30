# Lunaria changes to Plasma's shell package (sourced by Plasma at login, from
# ~/.config/plasma-workspace/env/).
#
# Plasma reads the lock screen, the panel window, the widget explorer... from
# its shell package. This copies that package to ~/.local/share, then goes
# through ~/.local/share/lunaria-shell/, laid out like the package:
#   contents/x/File.qml       replaces (or adds) that file
#   contents/x/File.qml.sed   a sed script that patches the stock file; when
#                             the file does not exist it is skipped
# It is rebuilt at every login so it follows Plasma updates, and removed if
# the Lunaria files are gone.
# It runs in a subshell: nothing here can stop the session from starting.
(
  shell_id=org.kde.plasma.desktop
  data="${XDG_DATA_HOME:-$HOME/.local/share}"
  ours="$data/lunaria-shell"
  dst="$data/plasma/shells/$shell_id"

  # never touch a shell package that we did not create
  if [ -e "$dst" ] && [ ! -e "$dst/.lunaria" ]; then
    exit 0
  fi
  rm -rf "$dst"

  src=""
  for d in $(printf '%s' "${XDG_DATA_DIRS:-/usr/local/share:/usr/share}" | tr ':' ' '); do
    if [ -d "$d/plasma/shells/$shell_id/contents" ]; then
      src="$d/plasma/shells/$shell_id"
      break
    fi
  done
  [ -n "$src" ] && [ -d "$ours/contents" ] || exit 0

  # KPackage refuses files outside the package folder, so these are copies
  mkdir -p "${dst%/*}" || exit 0
  cp -RL "$src" "$dst" || { rm -rf "$dst"; exit 0; }
  touch "$dst/.lunaria"
  cd "$ours" || exit 0
  find contents -type f | while IFS= read -r f; do
    case "$f" in
      *.sed)
        if [ -f "$dst/${f%.sed}" ]; then sed -i -f "$f" "$dst/${f%.sed}"; fi ;;
      *)
        mkdir -p "$dst/${f%/*}" && cp -f "$f" "$dst/$f" ;;
    esac
  done
)

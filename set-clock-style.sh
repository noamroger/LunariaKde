#!/usr/bin/env bash
# Changes the clock of the Lunaria lock screen and login screen.
#
#   ./set-clock-style.sh bold       a huge, heavy time (default)
#   ./set-clock-style.sh classic    date above a large time
#   ./set-clock-style.sh inverted   large time above the date
#   ./set-clock-style.sh stacked    hours above minutes
#   ./set-clock-style.sh text       the time in words ("twelve o'clock")
#   ./set-clock-style.sh one        a short date above a large time
#
# After a one-line install this script is in ~/.local/share/lunaria-kde/.
# The login screen is system-wide: sudo asks for your password (add --no-sddm
# to change only the lock screen). Your choice is kept when you reinstall.
set -euo pipefail
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
CONF="${XDG_CONFIG_HOME:-$HOME/.config}"
STYLES="bold classic inverted stacked text one"

STYLE="${1:-}"
SDDM=1
[ "${2:-}" = --no-sddm ] && SDDM=0
if [ -z "$STYLE" ] || [ "$STYLE" = -h ] || [ "$STYLE" = --help ]; then
  sed -n '2,13p' "$0"
  exit 0
fi
case " $STYLES " in
  *" $STYLE "*) ;;
  *) echo "Unknown clock style: $STYLE (use one of: $STYLES)" >&2; exit 1 ;;
esac

line="    property string clockStyle: \"$STYLE\""
done_any=0
# the lock screen files, and the shell package copy the screen locker reads
for f in "$DATA/lunaria-shell/contents/lockscreen/LockScreen.qml" \
         "$DATA/plasma/shells/org.kde.plasma.desktop/contents/lockscreen/LockScreen.qml"; do
  if [ -f "$f" ] && grep -q '^    property string clockStyle:' "$f"; then
    sed -i "s|^    property string clockStyle:.*|$line|" "$f"
    done_any=1
  fi
done
[ "$done_any" = 1 ] && echo "Lock screen clock: $STYLE" \
  || echo "The Lunaria lock screen is not installed: run install.sh first." >&2

SDDM_CONF=/usr/share/sddm/themes/lunaria/theme.conf
if [ "$SDDM" = 1 ] && [ -f "$SDDM_CONF" ]; then
  if sudo sed -i "s/^clockStyle=.*/clockStyle=$STYLE/" "$SDDM_CONF"; then
    echo "Login screen clock: $STYLE"
  else
    echo "The login screen was not changed." >&2
  fi
fi

printf '%s\n' "$STYLE" > "$CONF/lunaria-clock-style"

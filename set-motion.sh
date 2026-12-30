#!/usr/bin/env bash
# Chooses how much Lunaria moves.
#
#   ./set-motion.sh full       windows, menus and widgets glide and grow (default)
#   ./set-motion.sh reduced    short fades only: nothing slides, grows or repeats
#
# After a one-line install this script is in ~/.local/share/lunaria-kde/.
# The speed is a setting of KDE (System Settings > Animations): Lunaria follows
# it, and "Instant" there turns every animation off.
# Your choice is kept when you reinstall. The login screen does not change.
set -euo pipefail
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
CONF="${XDG_CONFIG_HOME:-$HOME/.config}"
SAVED="$CONF/lunaria-motion"

mode="${1:-}"
case "$mode" in
  full|reduced) ;;
  # used by install.sh
  saved) mode="$(cat "$SAVED" 2>/dev/null || echo full)"; [ "$mode" = reduced ] || mode=full ;;
  ""|-h|--help) sed -n '2,11p' "$0"; exit 0 ;;
  *) echo "Unknown choice: $mode (use full or reduced)" >&2; exit 1 ;;
esac
if [ "$mode" = reduced ]; then reduced=true; full=false; else reduced=false; full=true; fi

# widgets, lock screen, volume pill: a line of their Theme.qml. The shell
# package is rebuilt from lunaria-shell at each login.
for dir in "$DATA/plasma" "$DATA/lunaria-shell" "$DATA/lunaria-qml" "$DATA/lunaria-krunner" "$DATA"/kwin*; do
  [ -d "$dir" ] || continue
  find "$dir" -path '*/lunaria/Theme.qml' -exec \
    sed -i "s|^\( *readonly property bool reducedMotion:\).*|\1 $reduced|" {} +
done

# KWin: the Lunaria effects read ReducedMotion. The popups of the bar and the
# desktops slide with effects of KWin that can only slide: others fade them.
kwin=("lunaria_open" "lunaria_minimize" "lunaria_popups" "lunaria_resize")
for name in "${kwin[@]}"; do
  kwriteconfig6 --file kwinrc --group "Effect-$name" --key ReducedMotion --type bool "$reduced"
done
kwriteconfig6 --file kwinrc --group Plugins --key slidingpopupsEnabled --type bool "$full"
kwriteconfig6 --file kwinrc --group Plugins --key slideEnabled --type bool "$full"
kwriteconfig6 --file kwinrc --group Plugins --key fadedesktopEnabled --type bool "$reduced"
printf '%s\n' "$mode" > "$SAVED"

# now, without logging out
qdbus=""
for q in qdbus6 qdbus-qt6 qdbus; do command -v "$q" >/dev/null 2>&1 && { qdbus="$q"; break; }; done
effects() { [ -n "$qdbus" ] && "$qdbus" org.kde.KWin /Effects "org.kde.kwin.Effects.$1" "$2" >/dev/null 2>&1 || true; }
if [ "$mode" = reduced ]; then
  effects unloadEffect slidingpopups; effects unloadEffect slide; effects loadEffect fadedesktop
else
  effects unloadEffect fadedesktop; effects loadEffect slidingpopups; effects loadEffect slide
fi
for name in "${kwin[@]}"; do effects reconfigureEffect "$name"; done

echo "Animations: $mode. Log out and back in to change the widgets too."

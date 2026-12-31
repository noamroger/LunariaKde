#!/usr/bin/env bash
# Changes the Lunaria launcher logo (the icon on the left of the taskbar).
#
#   ./set-logo.sh sparkle|orbit|crescent|halo|classic   a built-in logo
#   ./set-logo.sh ~/Pictures/my-logo.svg               your own SVG or PNG
#
# After a one-line install this script is in ~/.local/share/lunaria-kde/.
# Your choice is kept when you reinstall.
# Plasma is restarted so the new logo shows right away (add --no-reload to skip).
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
ICONS="$DATA/icons/hicolor"

LOGO="${1:-}"
RELOAD=1
[ "${2:-}" = --no-reload ] && RELOAD=0
if [ -z "$LOGO" ] || [ "$LOGO" = -h ] || [ "$LOGO" = --help ]; then
  sed -n '2,9p' "$0"
  printf 'Built-in logos: %s\n' "$(cd "$HERE/icons/logos" && ls ./*.svg | sed 's|^\./||; s|\.svg$||' | tr '\n' ' ')"
  exit 0
fi

if [ -f "$HERE/icons/logos/$LOGO.svg" ]; then
  SRC="$HERE/icons/logos/$LOGO.svg"
  SAVED="$LOGO"
elif [ -f "$LOGO" ]; then
  case "$LOGO" in *.svg|*.SVG|*.png|*.PNG) ;; *) echo "The logo must be an .svg or .png file." >&2; exit 1 ;; esac
  # a copy of your file: it may move, and an update needs it again
  mkdir -p "$DATA/lunaria"
  SAVED="$DATA/lunaria/logo.${LOGO##*.}"
  [ "$LOGO" -ef "$SAVED" ] || cp -f "$LOGO" "$SAVED"
  SRC="$SAVED"
else
  echo "Unknown logo: $LOGO (use a built-in name or an existing .svg/.png file)" >&2
  exit 1
fi

rm -f "$ICONS/scalable/apps/lunaria-start.svg" "$ICONS/256x256/apps/lunaria-start.png"
case "$SRC" in
  *.svg|*.SVG) mkdir -p "$ICONS/scalable/apps"; cp -f "$SRC" "$ICONS/scalable/apps/lunaria-start.svg" ;;
  *.png|*.PNG) mkdir -p "$ICONS/256x256/apps"; cp -f "$SRC" "$ICONS/256x256/apps/lunaria-start.png" ;;
esac
command -v gtk-update-icon-cache >/dev/null && gtk-update-icon-cache -q -f -t "$ICONS" 2>/dev/null || true
kwriteconfig6 --file lunariarc --group Look --key Logo "$SAVED"
echo "Launcher logo set to: $LOGO"

if [ "$RELOAD" = 1 ] && pgrep -x plasmashell >/dev/null; then
  echo "Restarting Plasma to show it…"
  if command -v kquitapp6 >/dev/null; then kquitapp6 plasmashell >/dev/null 2>&1 || true; fi
  # a second one started too early would quit at once
  for _ in $(seq 20); do pgrep -u "$(id -u)" -x plasmashell >/dev/null || break; sleep 0.5; done
  if command -v kstart >/dev/null; then kstart plasmashell >/dev/null 2>&1 || true; else (setsid plasmashell >/dev/null 2>&1 &); fi
fi

#!/bin/sh
# Turns "Do not disturb" on or off, with a word on screen. Meta+N runs it (see
# org.lunaria.dnd.desktop); the keys are in System Settings > Shortcuts.
# Plasma's own shortcut belongs to the notification applet that Lunaria replaces.
now="$(date +%Y%m%d%H%M%S)"
# word KEY ENGLISH: the message in your language, from the .desktop file
word() {
  kreadconfig6 --file "${XDG_DATA_HOME:-$HOME/.local/share}/applications/org.lunaria.dnd.desktop" \
    --group "Desktop Entry" --key "X-Lunaria-$1" --default "$2"
}
# KDE writes the end as "2027,1,31,9,30,0"
until="$(kreadconfig6 --file plasmanotifyrc --group DoNotDisturb --key Until \
  | awk -F, 'NF >= 5 { printf "%04d%02d%02d%02d%02d%02d", $1, $2, $3, $4, $5, $6 }')"
if [ "${until:-0}" -gt "$now" ]; then
  kwriteconfig6 --notify --file plasmanotifyrc --group DoNotDisturb --key Until --delete
  icon=notifications; text="$(word Off "Notifications are back")"
else
  # until it is turned off: a year, as the button of the notification center does
  kwriteconfig6 --notify --file plasmanotifyrc --group DoNotDisturb --key Until \
    "$(date -d '+1 year' +%Y,%-m,%-d,%-H,%-M,%-S)"
  icon=notifications-disabled; text="$(word On "Do not disturb")"
fi
for q in qdbus6 qdbus-qt6 qdbus; do
  if command -v "$q" >/dev/null 2>&1; then
    exec "$q" org.kde.plasmashell /org/kde/osdService org.kde.osdService.showText "$icon" "$text" >/dev/null
  fi
done

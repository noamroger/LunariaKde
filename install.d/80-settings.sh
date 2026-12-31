# shellcheck shell=bash
# Lunaria Settings: the app (settings/), its shortcuts, and the look chosen in it
# (accent, transparency, density), put back at each update.
packages apt qml6-module-org-kde-plasma-plasma5support kdialog
packages dnf plasma5support kdialog
packages pacman plasma5support kdialog
packages zypper kdialog
UPDATE_CHECK=1
add_flag --no-update-check UPDATE_CHECK 0 "never look for a new version of Lunaria"
remember UPDATE_CHECK
# shellcheck source=../settings/look.sh
. "$HERE/settings/look.sh"

SETTINGS_ID=org.lunaria.settings
SETTINGS_APP="$DATA/applications/$SETTINGS_ID.desktop"
SETTINGS_KCM="$DATA/plasma/systemsettings/externalmodules/$SETTINGS_ID.desktop"
# plasmawindowed gives every window its own name and icon: with this file, the
# bar and Alt+Tab show those of Lunaria Settings
SETTINGS_WINDOW="$DATA/applications/org.kde.plasmawindowed.desktop"
SETTINGS_ICON="$DATA/icons/hicolor/scalable/apps/lunaria-settings.svg"
SETTINGS_DND="$DATA/applications/org.lunaria.dnd.desktop"
SETTINGS_NOTIFY="$DATA/knotifications6/lunaria_updates.notifyrc"

settings_files() {
  local ui="$DATA/plasma/plasmoids/$SETTINGS_ID/contents/ui" place
  copy_dirs "$HERE/settings" "$DATA/plasma/plasmoids"
  # where the app, and the bar when it looks for updates, find lunaria-settings.sh
  for place in "$ui" "$DATA/plasma/plasmoids/org.lunaria.activitybar/contents/ui"; do
    printf '.pragma library\n// Written by install.sh\nvar home = "%s";\n' "$(printf '%s' "$HERE" | sed 's/[\\"]/\\&/g')" > "$place/place.js"
  done
  mkdir -p "${SETTINGS_NOTIFY%/*}"
  cp -f "$HERE/plasmoids/org.lunaria.activitybar/contents/notify/lunaria_updates.notifyrc" "$SETTINGS_NOTIFY"
  mkdir -p "${SETTINGS_APP%/*}" "${SETTINGS_KCM%/*}"
  mkdir -p "${SETTINGS_ICON%/*}"
  cp -f "$HERE/settings/lunaria-settings.svg" "$SETTINGS_ICON"
  cp -f "$HERE/settings/$SETTINGS_ID.desktop" "$SETTINGS_APP"
  if [ ! -e "$SETTINGS_WINDOW" ] || grep -q "$SETTINGS_ID" "$SETTINGS_WINDOW"; then
    { cat "$SETTINGS_APP"; echo NoDisplay=true; } > "$SETTINGS_WINDOW"
  fi
  # the same entry in System Settings, among the pages about the look
  { cat "$SETTINGS_APP"; printf 'X-KDE-System-Settings-Parent-Category=appearance\nX-KDE-Weight=1\n'; } > "$SETTINGS_KCM"
  mkdir -p "$DATA/lunaria"
  cp -f "$HERE/settings/toggle-dnd.sh" "$DATA/lunaria/"
  sed "s|@DATA@|$DATA|" "$HERE/settings/org.lunaria.dnd.desktop" > "$SETTINGS_DND"
  # every file of the theme is in place now, and nothing has read them yet
  look_apply
}

settings_remove() {
  rm -rf "$DATA/plasma/plasmoids/$SETTINGS_ID"
  if grep -qs "$SETTINGS_ID" "$SETTINGS_WINDOW"; then rm -f "$SETTINGS_WINDOW"; fi
  rm -f "$SETTINGS_ICON" "$SETTINGS_APP" "$SETTINGS_KCM" "$SETTINGS_DND" "$SETTINGS_NOTIFY" "$DATA/lunaria/toggle-dnd.sh" "$DATA/lunaria/update.sh" "$DATA/lunaria/job" "$DATA/lunaria/update-check" "$DATA/lunaria/update-check.lock" "$DATA"/lunaria/logo.*
  k --file kglobalshortcutsrc --group services --group org.lunaria.dnd.desktop --key _launch --delete
  rmdir "$DATA/lunaria" "${SETTINGS_KCM%/*}" 2>/dev/null || true
}

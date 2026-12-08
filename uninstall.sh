#!/usr/bin/env bash
# Removes Lunaria and restores the settings backed up by install.sh.
set -euo pipefail
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
CONF="${XDG_CONFIG_HOME:-$HOME/.config}"

BACKUP=""
[ -f "$CONF/lunaria-last-backup" ] && BACKUP="$(cat "$CONF/lunaria-last-backup")"

# Remember the pinned taskbar apps so a later reinstall keeps them
PINS="$(awk -F= '/^\[/{sec=$0} /^launchers=/ && sec ~ /\[Configuration\]\[General\]/ && $2 != "" {sub(/^launchers=/, ""); print; exit}' \
  "$CONF/plasma-org.kde.plasma.desktop-appletsrc" 2>/dev/null || true)"
[ -n "$PINS" ] && printf '%s\n' "$PINS" > "$CONF/lunaria-launchers"

plasma-apply-lookandfeel -a org.kde.breeze.desktop >/dev/null 2>&1 || true

if [ -n "$BACKUP" ] && [ -d "$BACKUP" ]; then
  echo "Restoring $BACKUP"
  # plasmashell rewrites its config when it quits: stop it during the copy
  command -v kquitapp6 >/dev/null && kquitapp6 plasmashell >/dev/null 2>&1 || true
  cp -a "$BACKUP"/. "$CONF/"
  command -v kstart >/dev/null && (kstart plasmashell >/dev/null 2>&1 &) || true
else
  echo "No backup found: switching back to the default Breeze theme."
  kwriteconfig6 --file kdeglobals --group KDE --key widgetStyle Breeze
  kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key library org.kde.breeze
  kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme Breeze
fi

# Loading screen and icons: back to Breeze when they still point to Lunaria
# (the backup may come from a previous Lunaria install)
case "$(kreadconfig6 --file ksplashrc --group KSplash --key Theme 2>/dev/null)" in
  org.lunaria.*) kwriteconfig6 --file ksplashrc --group KSplash --key Theme org.kde.breeze.desktop ;;
esac
case "$(kreadconfig6 --file kdeglobals --group Icons --key Theme 2>/dev/null)" in
  Lunaria|Lunaria-Dark) kwriteconfig6 --file kdeglobals --group Icons --key Theme breeze ;;
esac

# KRunner back to its default place, unless the backup had its own setting
if [ -z "$BACKUP" ] || [ ! -f "$BACKUP/krunnerrc" ]; then
  kwriteconfig6 --file krunnerrc --group General --key FreeFloating --delete
fi
# KRunner gets Alt+Space back from the Index launcher (the backup may come
# from a previous Lunaria install, so check the value itself)
k_tab=$'\t'
if [ "$(kreadconfig6 --file kglobalshortcutsrc --group services --group org.kde.krunner.desktop \
        --key _launch 2>/dev/null)" = "Alt+F2${k_tab}Search" ]; then
  kwriteconfig6 --file kglobalshortcutsrc --group services --group org.kde.krunner.desktop \
    --key _launch --delete
fi

# Stock lock screen again: drop the shell package copy made at login
rm -f "$CONF/plasma-workspace/env/lunaria-lockscreen.sh"
rm -rf "$DATA/lunaria-lockscreen"
SHELLPKG="$DATA/plasma/shells/org.kde.plasma.desktop"
[ -e "$SHELLPKG/.lunaria" ] && rm -rf "$SHELLPKG"

# Login screen: back to the previous SDDM theme (asks for sudo)
if [ -d /usr/share/sddm/themes/lunaria ] && command -v sudo >/dev/null; then
  prev="$(cat "$CONF/lunaria-sddm-previous" 2>/dev/null || true)"
  echo "Restoring the login screen (sudo may ask for your password)"
  if [ -n "$prev" ]; then
    sudo kwriteconfig6 --file /etc/sddm.conf.d/kde_settings.conf --group Theme --key Current "$prev" || true
  else
    sudo kwriteconfig6 --file /etc/sddm.conf.d/kde_settings.conf --group Theme --key Current --delete || true
  fi
  sudo rm -rf /usr/share/sddm/themes/lunaria /etc/sddm.conf.d/lunaria.conf || true
  rm -f "$CONF/lunaria-sddm-previous"
fi

# Terminal back to its default profile, unless the backup had its own
if [ "$(kreadconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile 2>/dev/null)" = Lunaria.profile ]; then
  kwriteconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile --delete
fi

# Turn the Lunaria effects off and the default ones back on
kwriteconfig6 --file kwinrc --group Plugins --key lunaria_openEnabled false
kwriteconfig6 --file kwinrc --group Plugins --key lunaria_minimizeEnabled false
kwriteconfig6 --file kwinrc --group Plugins --key scaleEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key magiclampEnabled true

rm -rf "$DATA/plasma/desktoptheme/lunaria" \
       "$DATA"/plasma/look-and-feel/org.lunaria.desktop* \
       "$DATA/aurorae/themes/Lunaria" "$DATA/aurorae/themes/LunariaDark" \
       "$DATA"/wallpapers/Lunaria* \
       "$DATA"/kwin*/effects/lunaria_* \
       "$DATA/plasma/plasmoids/org.lunaria.activitybar" \
       "$DATA/plasma/plasmoids/org.lunaria.weather" \
       "$DATA"/plasma/plasmoids/org.lunaria.* \
       "$DATA/icons/Lunaria" "$DATA/icons/Lunaria-Dark" \
       "$DATA/konsole/Lunaria.profile" "$DATA/konsole/Lunaria.colorscheme" \
       "$DATA/icons/hicolor/256x256/apps/lunaria-start.png" \
       "$CONF/Kvantum/KvLunaria" "$CONF/Kvantum/KvLunariaDark" \
       "$DATA/icons/hicolor/scalable/apps/lunaria-start.svg" \
       "$DATA/color-schemes/LunariaDark.colors" "$DATA/color-schemes/LunariaLight.colors"
# WhiteSur icons, the Bibata cursor and the DM Sans font stay installed
# (other themes can use them). To remove them too:
#   rm -rf ~/.local/share/icons/WhiteSur* ~/.local/share/icons/Bibata-Modern-Ice ~/.local/share/fonts/DMSans*.ttf
rm -f "$CONF/lunaria-last-backup"

command -v qdbus6 >/dev/null && qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
echo "Lunaria is uninstalled. Log out and back in to finish."

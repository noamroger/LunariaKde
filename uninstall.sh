#!/usr/bin/env bash
# Désinstalle Lunaria et restaure la config sauvegardée par install.sh.
set -euo pipefail
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
CONF="${XDG_CONFIG_HOME:-$HOME/.config}"

BACKUP=""
[ -f "$CONF/lunaria-last-backup" ] && BACKUP="$(cat "$CONF/lunaria-last-backup")"

plasma-apply-lookandfeel -a org.kde.breeze.desktop >/dev/null 2>&1 || true

if [ -n "$BACKUP" ] && [ -d "$BACKUP" ]; then
  echo "Restauration de $BACKUP"
  # plasmashell réécrit sa config en quittant : on l'arrête pendant la copie
  command -v kquitapp6 >/dev/null && kquitapp6 plasmashell >/dev/null 2>&1 || true
  cp -a "$BACKUP"/. "$CONF/"
  command -v kstart >/dev/null && (kstart plasmashell >/dev/null 2>&1 &) || true
else
  echo "Aucune sauvegarde trouvée : retour au thème Breeze par défaut."
fi

rm -rf "$DATA/plasma/desktoptheme/lunaria" \
       "$DATA"/plasma/look-and-feel/org.lunaria.desktop* \
       "$DATA/aurorae/themes/Lunaria" "$DATA/aurorae/themes/LunariaDark" \
       "$DATA"/wallpapers/Lunaria* \
       "$DATA/icons/hicolor/scalable/apps/lunaria-start.svg" \
       "$DATA/color-schemes/LunariaDark.colors" "$DATA/color-schemes/LunariaLight.colors"
# Les icônes WhiteSur, le curseur Bibata et la police DM Sans restent installés
# (tu peux les garder pour d'autres thèmes). Pour les retirer :
#   rm -rf ~/.local/share/icons/WhiteSur* ~/.local/share/icons/Bibata-Modern-Ice ~/.local/share/fonts/DMSans*.ttf
rm -f "$CONF/lunaria-last-backup"

echo "Lunaria est désinstallé. Déconnecte-toi puis reconnecte-toi pour finir."

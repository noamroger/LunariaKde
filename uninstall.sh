#!/usr/bin/env bash
# Removes Lunaria and restores the settings backed up by install.sh.
# What each part of the theme removes is in install.d/NN-name.sh.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=install.d/lib.sh
. "$HERE/install.d/lib.sh"
load_modules

# The newest backup made before Lunaria: an update backs up Lunaria's own settings
BACKUP=""
for dir in "$CONF"/lunaria-backup-*/; do   # oldest first
  [ -d "$dir" ] || continue
  grep -qsx 'name=lunaria' "$dir/plasmarc" && continue
  grep -qs '^plugin=org\.lunaria\.' "$dir/plasma-org.kde.plasma.desktop-appletsrc" && continue
  [ -d "$dir/Kvantum/KvLunaria" ] && continue   # made after an install that was interrupted
  BACKUP="${dir%/}"
done

# Remember the pinned taskbar apps so a later reinstall keeps them
PINS="$(read_launchers)"
[ -n "$PINS" ] && printf '%s\n' "$PINS" > "$CONF/lunaria-launchers"

# without a backup, the bar must not stay full of widgets that are gone
BREEZE=(-a org.kde.breeze.desktop)
[ -n "$BACKUP" ] || BREEZE+=(--resetLayout)
plasma-apply-lookandfeel "${BREEZE[@]}" >/dev/null 2>&1 || true

if [ -n "$BACKUP" ]; then
  echo "Restoring $BACKUP"
  # plasmashell rewrites its config when it quits: stop it during the copy
  stop_shell
  cp -a "$BACKUP"/. "$CONF/"
  if have kstart; then (kstart plasmashell >/dev/null 2>&1 &) || true; fi
else
  echo "No backup found: switching back to the default Breeze theme."
fi

# With or without a backup: it may come from a previous Lunaria install
run_hook_reversed remove
rm -f "$CONF/lunaria-last-backup"
if [ -f "$CONF/$LUNARIA_RC" ]; then echo "Your Lunaria choices stay in $CONF/$LUNARIA_RC for a later install; delete it to forget them."; fi

if [ -n "$QDBUS" ]; then "$QDBUS" org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true; fi
echo "Lunaria is uninstalled. Log out and back in to finish."

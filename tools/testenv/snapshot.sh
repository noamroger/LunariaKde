#!/bin/bash
# In the container: one line per installed file (checksum or link target) and
# per setting, so that two versions can be compared with diff.
cd ~ || exit 1
find .local/share .config/Kvantum .config/plasma-workspace \
  \( -path '*/icons/WhiteSur*' -o -path '*/icons/Bibata*' -o -path '*/share/RecentDocuments*' -o -path '*/baloo*' \
     -o -path '*/kactivitymanagerd*' -o -path '*/share/fonts*' -o -path '*/share/recently-used*' \) -prune \
  -o -type f -print -o -type l -print | sort | while IFS= read -r f; do
  if [ -L "$f" ]; then echo "$f -> $(readlink "$f")"; else echo "$f $(md5sum < "$f" | cut -c1-32)"; fi
done
for f in .config/*rc .config/kdeglobals .config/*appletsrc .config/gtk-*/*; do
  [ -f "$f" ] || continue
  awk -v f="$f" '/^\[/ { s = $0; next } NF { print f " " s " " $0 }' "$f"
done | sort

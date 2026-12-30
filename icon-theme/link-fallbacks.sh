#!/usr/bin/env bash
# Run by install.sh on an installed copy of the Lunaria icon theme:
#
#   link-fallbacks.sh <theme folder> <fallback theme>...
#
# Why: when KDE looks for an icon, it asks each theme in turn and, inside one
# theme, also tries shorter names ("audio-volume-high" -> "audio-volume" ->
# "audio" -> "audio-x-generic"). So a theme that draws "audio-x-generic" would
# also answer for the volume icon, "folder" for the "folder-new" button,
# "user-trash" for "user-trash-symbolic"... before the fallback themes are
# even asked.
#
# This script finds every icon of the fallback themes that would be caught
# that way and links it into the Lunaria theme under its exact name (with the
# folder layout of the fallback theme), so KDE finds the right icon first.
set -euo pipefail

THEME="${1:?usage: link-fallbacks.sh <theme folder> <fallback theme>...}"
shift
OUT="$THEME/fallback"
rm -rf "$OUT"
mkdir -p "$OUT"

# names the Lunaria theme draws (files and aliases)
OURS="$(mktemp)"; trap 'rm -f "$OURS"' EXIT
find "$THEME" -path "$OUT" -prune -o \( -type f -o -type l \) -name '*.svg' -print \
  | sed 's|.*/||; s|\.svg$||' | sort -u > "$OURS"

# every folder a theme can live in, in KDE's search order
bases=("${XDG_DATA_HOME:-$HOME/.local/share}/icons" "$HOME/.icons")
IFS=: read -r -a xdg <<< "${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
for d in "${xdg[@]}"; do [ -n "$d" ] && bases+=("$d/icons"); done

# list "<theme><TAB><theme folder><TAB><sub folder><TAB><file name>" for every icon
list_icons() {
  local t b dirs d
  for t in "$@"; do
    for b in "${bases[@]}"; do
      [ -f "$b/$t/index.theme" ] || continue
      dirs="$(awk -F= '/^\[/ { on = ($0 == "[Icon Theme]"); next } on && $1 ~ /^(Scaled)?Directories$/ { print $2 }' "$b/$t/index.theme" | tr ',' '\n')"
      while IFS= read -r d; do
        [ -n "$d" ] && [ -d "$b/$t/$d" ] || continue
        find "$b/$t/$d/" -maxdepth 1 \( -type f -o -type l \) \( -name '*.svg' -o -name '*.svgz' -o -name '*.png' \) \
          -printf "$t\t$b/$t\t$d\t%f\n" 2>/dev/null
      done <<< "$dirs"
    done
  done
}

# pick the icons KDE would wrongly answer with a Lunaria drawing; same rules
# as KIconLoaderPrivate::findMatchingIcon (kiconthemes)
picks="$(list_icons "$@" | awk -F'\t' -v ours="$OURS" '
  BEGIN {
    while ((getline line < ours) > 0) S[line] = 1
    split("text application image audio inode video message model multipart x-content x-epoc", m, " ")
    for (i in m) MT[m[i]] = 1
  }
  function caught(name,   c, sym, gen, r) {
    if (name in S) return 0
    c = name; sym = (c ~ /-symbolic$/); gen = (c ~ /-x-generic$/)
    while (c != "") {
      if (c in S) return 1
      if (gen) return 0
      if (sym) { sub(/-symbolic$/, "", c); if (c in S) return 1 }
      r = match(c, /-[^-]*$/)
      if (r > 2) {
        c = substr(c, 1, r - 1); sub(/-x$/, "", c); if (sym) c = c "-symbolic"
      } else if (c in MT) { c = c "-x-generic"; gen = 1 }
      else return 0
    }
    return 0
  }
  {
    name = $4; sub(/\.(svgz?|png)$/, "", name)
    # the first fallback theme that has the icon provides all its sizes
    if ((name in owner) && owner[name] != $1) next
    if (!(name in seen)) { seen[name] = 1; hit[name] = caught(name) }
    if (!hit[name]) next
    owner[name] = $1
    print $1 "\t" $2 "\t" $3 "\t" $4
  }')"

[ -n "$picks" ] || exit 0

# links, one sub folder per fallback theme folder (one "ln" for each folder:
# there are thousands of icons)
printf '%s\n' "$picks" | awk -F'\t' '!seen[$1 FS $3]++ { print $1 "\t" $3 }' | while IFS=$'\t' read -r t d; do
  mkdir -p "$OUT/$t/$d"
  printf '%s\n' "$picks" | awk -F'\t' -v t="$t" -v d="$d" \
    '$1 == t && $3 == d && !seen[$4]++ { print $2 "/" $3 "/" $4 }' | xargs -d '\n' ln -s -t "$OUT/$t/$d"
done

# declare those folders in index.theme with the settings of the original ones
sections="$(printf '%s\n' "$picks" | awk -F'\t' '!seen[$1 FS $3]++ { print $1 "\t" $2 "\t" $3 }' \
  | while IFS=$'\t' read -r t root d; do
      printf '\n[fallback/%s/%s]\n' "$t" "$d"
      awk -v sec="[$d]" '$0 == sec { on = 1; next } /^\[/ { on = 0 } on && /^(Size|Scale|Context|Type|MinSize|MaxSize|Threshold)=/' \
        "$root/index.theme"
    done)"
newdirs="$(printf '%s\n' "$sections" | sed -n 's/^\[\(fallback\/.*\)\]$/\1/p' | paste -sd, -)"
sed -i "s|^Directories=\(.*\)$|Directories=\1,$newdirs|" "$THEME/index.theme"
printf '%s\n' "$sections" >> "$THEME/index.theme"
echo "$(printf '%s\n' "$picks" | wc -l) icons linked from: $*"

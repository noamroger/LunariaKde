#!/usr/bin/env bash
# Can everything be read with any accent colour? Applies light, dark and vivid
# colours to copies of the app style and of the color schemes, as Lunaria
# Settings does, and runs check-contrast.py on them. Also checks the colours of
# the bar, the popups, the session screens and Lunaria Settings.
#
#   tools/check-accents.sh [#RRGGBB ...]
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$(mktemp -d)"; trap 'rm -rf "$WORK"' EXIT
# shellcheck source=../settings/look.sh
. "$HERE/settings/look.sh"
[ $# -gt 0 ] || set -- "#FFFF00" "#FFFFFF" "#FFD6E7" "#00FF66" "#000000" "#101060" "#4781FF" \
  "$(look_hex orange)" "$(look_hex graphite)" "$(look_hex red)"

one() { # one HEX: on the files
  local hex="$1" dir="$WORK/${1#\#}"
  DATA="$dir/data"; CONF="$dir/conf"; TMP="$dir"
  mkdir -p "$DATA/plasma/desktoptheme" "$DATA/aurorae/themes" "$DATA/color-schemes"
  look_originals; look_accent "$hex"
  python3 "$HERE/tools/check-contrast.py" "$CONF"/Kvantum/KvLunaria*/ "$DATA"/color-schemes/*.colors > "$dir/out" 2>&1 \
    || { echo "$hex:"; cat "$dir/out"; return 1; }
  # white on the accent; the accent on dark glass and on a dark card; white words on a button
  python3 - "$hex" "$(look_shade "$hex" shell 1)" "$(look_shade "$hex" light 2)" "$HERE/tools" <<'PY'
import importlib.util, sys
hex_, accent, fill, tools = sys.argv[1:]
spec = importlib.util.spec_from_file_location("c", tools + "/check-contrast.py")
c = importlib.util.module_from_spec(spec); spec.loader.exec_module(c)
bad = [f"{hex_}: {a} on {b}: {c.contrast(c.rgb(a), c.rgb(b)):.2f} (at least {least})"
       for a, b, least in (("#FFFFFF", accent, 3.5), (accent, "#26323E", 2.4), (accent, "#17191D", 3), ("#FFFFFF", fill, 4.5))
       if c.contrast(c.rgb(a), c.rgb(b)) < least]
print("\n".join(bad) or f"{hex_} ok: {accent} in the bar, {fill} behind words")
sys.exit(bool(bad))
PY
}
jobs=()
for hex in "$@"; do one "$hex" & jobs+=($!); done
code=0
for j in "${jobs[@]}"; do wait "$j" || code=1; done
exit "$code"

# shellcheck shell=bash
# Accent, transparency and density: rewrites the installed copies of the theme.
# Sourced by install.d/80-settings.sh and by lunaria-settings.sh, which have
# install.d/lib.sh and its variables. The choices are in ~/.config/lunariarc:
#   [Look] Accent=blue|violet|...|#RRGGBB  Glass=clear|standard|solid  Density=compact|standard|roomy
#
# The drawings always start again from the originals in $HERE, so that a colour
# can be changed any number of times.
LOOK_DIR="$HERE/settings"

look_get() { # look_get KEY DEFAULT
  local value
  value="$(kread --file "$LUNARIA_RC" --group Look --key "$1")"
  printf '%s' "${value:-$2}"
}

# look_hex ACCENT: #RRGGBB of a name or of a colour, nothing when it is neither
look_hex() {
  local hex
  hex="$(sed -n "s/.*name: \"$1\", color: \"\(#[0-9A-F]*\)\".*/\1/p" "$LOOK_DIR/org.lunaria.settings/contents/ui/accents.js" 2>/dev/null || true)"
  if [ -z "$hex" ]; then hex="$(printf '%s' "$1" | grep -iE '^#[0-9a-f]{6}$' | tr a-f A-F || true)"; fi
  printf '%s' "$hex"
}

# look_colors HEX: "palette old new" for each shade of colors.map. Operations:
#   accent        the colour itself, dark enough for white symbols on it (3.55:1,
#                 as the blue of Lunaria), light enough to be seen on dark surfaces
#   lighter X     the accent with a share X of white
#   read BG       the accent, darker or lighter until it reads on BG (4.5:1)
#   mix BG X      BG with a share X of the accent
look_colors() {
  awk -F'|' -v accent="${1#\#}" '
    function dec(s, i,  c) { c = toupper(substr(s, i, 2)); return (index(H, substr(c, 1, 1)) - 1) * 16 + index(H, substr(c, 2, 1)) - 1 }
    function split_hex(s, c) { c[1] = dec(s, 1); c[2] = dec(s, 3); c[3] = dec(s, 5) }
    function mix(a, b, t,  x, y, i, out) {
      split_hex(a, x); split_hex(b, y); out = ""
      for (i = 1; i <= 3; i++) out = out sprintf("%02X", int(x[i] * (1 - t) + y[i] * t + 0.5))
      return out
    }
    function light(s,  c, i, v, l) {
      split_hex(s, c); l = 0
      for (i = 1; i <= 3; i++) {
        v = c[i] / 255; v = v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ^ 2.4
        l += v * (i == 1 ? 0.2126 : i == 2 ? 0.7152 : 0.0722)
      }
      return l
    }
    function contrast(a, b,  x, y, t) { x = light(a); y = light(b); if (x < y) { t = x; x = y; y = t }; return (x + 0.05) / (y + 0.05) }
    function readable(c, bg, want,  to, t, out) {
      to = light(bg) > 0.18 ? "000000" : "FFFFFF"
      for (t = 0; t <= 1; t += 0.01) { out = mix(c, to, t); if (contrast(out, bg) >= want) return out }
      return to
    }
    BEGIN { H = "0123456789ABCDEF"; dark = readable(accent, "FFFFFF", 3.55); lit = readable(dark, "26323E", 2.5) }
    /^#/ || NF < 3 { next }
    { base = $1 == "light" ? dark : lit   # a black accent stays black on white
      new = $3 == "accent" ? base : $3 == "lighter" ? mix(base, "FFFFFF", $4) : $3 == "mix" ? mix($4, base, $5) : readable(base, $4, 4.5)
      if (toupper(accent) == "4781FF") new = $2   # the blue of Lunaria: as drawn
      print $1, $2, new }' "$LOOK_DIR/colors.map"
}
# look_shade HEX PALETTE NUMBER: one of them (1 is the accent)
look_shade() { look_colors "$1" | awk -v p="$2" -v n="$3" '$1 == p && ++i == n { print "#" $3; exit }'; }

# look_sed HEX PALETTE: sed script for the files of a palette, and for the
# glass parts that they contain. In two steps, for a new colour can be the old
# one of another line.
look_sed() {
  look_colors "$1" | awk -v p="$2" '
    function dec(s, i) { return (index(H, substr(s, i, 1)) - 1) * 16 + index(H, substr(s, i + 1, 1)) - 1 }
    function rgb(s) { return dec(s, 1) "," dec(s, 3) "," dec(s, 5) }
    BEGIN { H = "0123456789ABCDEF" }
    ($1 == p || $1 == "shell") && !seen[$2]++ { n++; old[n] = $2; new[n] = $3 }
    END {
      for (i = 1; i <= n; i++) { print "s/#" old[i] "/@h" i "@/gI"; print "s/\\b" rgb(old[i]) "\\b/@d" i "@/g" }
      for (i = 1; i <= n; i++) { print "s/@h" i "@/#" new[i] "/g"; print "s/@d" i "@/" rgb(new[i]) "/g" }
    }'
}

# look_accent_now: the accent of the widgets and session screens
look_accent_now() {
  local hex
  hex="$(look_hex "$(look_get Accent blue)")"
  look_shade "${hex:-$(look_hex blue)}" shell 1
}

# ------------------------------------------------------------ installed files
# look_originals: the drawings as they come with Lunaria
look_originals() {
  # over the installed files: Plasma and the apps are reading these folders
  cp -R "$HERE/desktoptheme/." "$DATA/plasma/desktoptheme/"
  cp -R "$HERE/aurorae/." "$DATA/aurorae/themes/"
  mkdir -p "$CONF/Kvantum"
  cp -R "$HERE"/kvantum/KvLunaria* "$CONF/Kvantum/"
  cp -f "$HERE"/color-schemes/*.colors "$DATA/color-schemes/"
}

look_qml() { # look_qml FIND-NAME SED-EXPRESSION: in every installed copy
  local dir
  for dir in "$DATA/plasma" "$DATA/lunaria-shell" "$DATA/lunaria-qml" "$DATA/lunaria-krunner" "$DATA"/kwin*; do
    if [ -d "$dir" ]; then find "$dir" -name "$1" -path '*una*' -exec sed -i "$2" {} +; fi
  done
}

look_accent() { # look_accent HEX
  local variant suffix
  for variant in light dark; do
    suffix=""; if [ "$variant" = dark ]; then suffix=Dark; fi
    look_sed "$1" "$variant" > "$TMP/look.sed"
    sed -i -f "$TMP/look.sed" "$CONF/Kvantum"/KvLunaria{,Files,Kirigami}$suffix/* \
      "$DATA/color-schemes/Lunaria$([ "$variant" = dark ] && echo Dark || echo Light).colors"
  done
  look_sed "$1" shell > "$TMP/look.sed"
  find "$DATA/plasma/desktoptheme/lunaria" -type f \( -name '*.svg' -o -name colors \) -exec sed -i -f "$TMP/look.sed" {} +
}
look_accent_qml() { # also when the accent goes back to the original one
  look_qml '*.qml' "s/^\( *readonly property color accent: \)\"#[0-9A-Fa-f]*\"/\1\"$(look_shade "$1" shell 1)\"/
    s/^\( *readonly property color accentHover: \)\"#[0-9A-Fa-f]*\"/\1\"$(look_shade "$1" shell 2)\"/"
}

look_glass() { # look_glass clear|standard|solid
  local file old clear solid new level=0 window=7
  case "$1" in clear) level=-0.3; window=18 ;; solid) level=1; window=0 ;; esac
  look_qml Theme.qml "s/^\( *readonly property real glassLevel: \).*/\1$level/"
  if [ "$1" = standard ]; then return 0; fi
  sed -i "s/^reduce_window_opacity=.*/reduce_window_opacity=$window/" "$CONF"/Kvantum/KvLunaria*/*.kvconfig
  while IFS='|' read -r file old clear solid; do
    case "$file" in '#'*) continue ;; esac
    if [ "$1" = clear ]; then new="$clear"; else new="$solid"; fi
    # only the fill of the surface: its rim and its highlights stay
    find "$DATA/plasma/desktoptheme/lunaria" "$DATA"/aurorae/themes/Lunaria* -path "*/$file" -exec \
      sed -i "s/fill-opacity=\"$old\"/fill-opacity=\"$new\"/g" {} +
  done < "$LOOK_DIR/glass.map"
}

# look_density compact|standard|roomy: room above and below the text of buttons,
# fields, tabs, lists and menus in the Qt apps
look_density() {
  local step file
  case "$1" in compact) step=-2 ;; roomy) step=2 ;; *) return 0 ;; esac
  for file in "$CONF"/Kvantum/KvLunaria*/*.kvconfig; do
    awk -v step="$step" '
      /^\[/ { on = /^\[(PanelButtonCommand|PanelButtonTool|ToolbarButton|IndicatorSpinBox|LineEdit|Tab|ComboBox|ItemView|MenuItem|MenuBarItem)\]/ }
      on && /^frame\.(top|bottom)=/ { split($0, a, "="); $0 = a[1] "=" (a[2] + step < 1 ? 1 : a[2] + step) }
      /^layout_spacing=/ { sub(/=.*/, "=" 6 + step) }
      { print }' "$file" > "$TMP/look.kvconfig"
    cat "$TMP/look.kvconfig" > "$file"
  done
}

# look_apply: puts the choices of lunariarc in the installed files
look_apply() {
  local accent
  accent="$(look_hex "$(look_get Accent blue)")"; accent="${accent:-$(look_hex blue)}"
  if [ "$accent" != "$(look_hex blue)" ]; then look_accent "$accent"; fi
  look_accent_qml "$accent"
  look_glass "$(look_get Glass standard)"
  look_density "$(look_get Density standard)"
}

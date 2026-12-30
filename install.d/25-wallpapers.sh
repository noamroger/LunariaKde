# shellcheck shell=bash
# Wallpapers, and the one shown on the desktop: Lunaria Dynamic follows the sun.
WALLPAPER=""
SCREEN_CORNERS=""
add_option --wallpaper WALLPAPER "" NAME "dynamic wallpaper: arc (default), dunes, silk, halo or clouds"
add_flag --screen-corners SCREEN_CORNERS true "rounded corners on the screen (drawn by the wallpaper)"

WALLPAPER_PLUGIN=org.lunaria.dynamic
WALLPAPER_KEPT='{}'      # JSON: containment of a desktop -> its plugin and settings

# desktop_script JAVASCRIPT: runs it in the desktop and prints its output
desktop_script() {
  if [ -n "$QDBUS" ]; then "$QDBUS" org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$1" 2>/dev/null || true; fi
}

# The town of the time zone, from the list every system has (no network):
# the wallpaper computes the sunrise and the sunset for it.
sun_place() {
  local tz="" tab place=""
  if have timedatectl; then tz="$(timedatectl show -p Timezone --value 2>/dev/null || true)"; fi
  if [ -z "$tz" ]; then tz="$(readlink -f /etc/localtime | sed -n 's|.*/zoneinfo/||p')"; fi
  for tab in /usr/share/zoneinfo/zone.tab /usr/share/zoneinfo/zone1970.tab; do
    if [ -z "$tz" ] || [ -n "$place" ] || [ ! -r "$tab" ]; then continue; fi
    # +4852+00220 is 48°52' N 2°20' E, with seconds in +404251-0740023
    place="$(awk -F'\t' -v tz="$tz" '
      function deg(s, d,  v) {
        v = substr(s, 2, d) + substr(s, 2 + d, 2) / 60 + substr(s, 4 + d, 2) / 3600
        return substr(s, 1, 1) == "-" ? -v : v
      }
      $3 == tz {
        i = match(substr($2, 2), /[+-]/) + 1
        town = tz; sub(/.*\//, "", town); gsub(/_/, " ", town)
        printf "var name = \"%s\";\nvar latitude = %.3f;\nvar longitude = %.3f;\n", town, deg(substr($2, 1, i - 1), 2), deg(substr($2, i), 3)
        exit
      }' "$tab")"
  done
  if [ -n "$place" ]; then
    printf '.pragma library\n// Written by install.sh from your time zone\n%s\n' "$place" \
      > "$DATA/plasma/wallpapers/$WALLPAPER_PLUGIN/contents/ui/place.js"
  fi
}

wallpapers_files() {
  local kept
  case "$WALLPAPER" in
    ""|arc|dunes|silk|halo|clouds) ;;
    *) echo "Unknown wallpaper: $WALLPAPER (arc, dunes, silk, halo or clouds)" >&2; exit 1 ;;
  esac
  # An update keeps your wallpaper: read it before the layout is reset. The
  # pictures Lunaria 1.x set by itself become dynamic.
  if [ "$UPGRADE" = 1 ] && [ -z "$WALLPAPER" ]; then
    kept="$(desktop_script '
var kept = {};
desktops().forEach(function (d) {
  if (d.screen < 0) return;
  var plugin = d.wallpaperPlugin, values = {};
  d.currentConfigGroup = ["Wallpaper", plugin, "General"];
  d.configKeys.forEach(function (k) { values[k] = String(d.readConfig(k)); });
  if (plugin === "org.kde.image" && (!values.Image || /\/wallpapers\/LunariaArc(Night)?\/?$/.test(values.Image))) return;
  kept[d.screen] = [plugin, values];
});
print(JSON.stringify(kept));')"
    case "$kept" in '{'*'}') WALLPAPER_KEPT="$kept" ;; esac
  fi
  copy_dirs "$HERE/wallpapers" "$DATA/wallpapers"
  copy_dirs "$HERE/wallpaper-plugin" "$DATA/plasma/wallpapers"
  sun_place
}

wallpapers_apply() {
  local set="${WALLPAPER:-arc}"
  desktop_script "
var kept = $WALLPAPER_KEPT;
desktops().forEach(function (d) {
  var own = kept[d.screen];
  d.wallpaperPlugin = own ? own[0] : '$WALLPAPER_PLUGIN';
  d.currentConfigGroup = ['Wallpaper', d.wallpaperPlugin, 'General'];
  if (own) {
    for (var k in own[1]) d.writeConfig(k, own[1][k]);
  } else {
    d.writeConfig('Set', '${set^}');
  }
  if ('$SCREEN_CORNERS' && d.wallpaperPlugin === '$WALLPAPER_PLUGIN') d.writeConfig('RoundCorners', true);
  d.reloadConfig();
});" >/dev/null
}

wallpapers_remove() {
  # a desktop that still uses the plugin would be left without a wallpaper
  desktop_script "
desktops().forEach(function (d) { if (d.wallpaperPlugin === '$WALLPAPER_PLUGIN') d.wallpaperPlugin = 'org.kde.image'; });" >/dev/null
  rm -rf "$DATA"/wallpapers/Lunaria* "$DATA/plasma/wallpapers/$WALLPAPER_PLUGIN"
}

#!/usr/bin/env bash
# Changes the settings of an installed Lunaria. The Lunaria Settings app runs
# it; it works in a terminal too.
#
#   lunaria-settings.sh get              every setting, as JSON
#   lunaria-settings.sh set KEY VALUE    changes one:
#     mode         light, dark or auto (follows the sun; Plasma 6.5 or newer)
#     accent       blue, violet, pink, red, orange, green, teal, graphite or #RRGGBB
#     glass        clear, standard or solid: bar, popups and windows
#     density      compact, standard or roomy: bar and Qt apps
#     logo         sparkle, orbit, crescent, halo, classic, or a .svg/.png file
#     bar-floating, bar-hide, app-icons, phone-pill, desktop-pill, switcher,
#     corners                                                        true or false
#     wallpaper    Arc, Dunes, Silk, Halo or Clouds
#     motion       full or reduced
#     clock        style of the clock of the lock screen (see set-clock-style.sh)
#     update-check true or false: look for a new version once a day
#     part:NAME    a part of the theme, for the next update: part:FIREFOX_THEME true
#   lunaria-settings.sh pick accent|logo a window to choose a colour or a picture
#   lunaria-settings.sh login            gives the login screen the same look (asks
#                                        for your password)
#   lunaria-settings.sh restart          restarts Plasma, for what it reads at startup
#   lunaria-settings.sh latest           the version of the last release (asks GitHub)
#   lunaria-settings.sh news             the version to announce, if there is one: the bar
#                                        runs it every hour, it asks GitHub once a day
#   lunaria-settings.sh update | apply   in a terminal window: the last version, or
#                                        the installation again with your choices
#   lunaria-settings.sh status           how the last one went, as JSON (dismiss forgets it)
#
# "set" prints "restart" when the bar has to restart to show the change.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../install.d/lib.sh
. "$HERE/install.d/lib.sh"
VARIANT=light; PACKAGES=1; DOWNLOAD=0; KEEP=1; UPGRADE=1
load_modules
recall_options
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT

SDDM_THEME_CONF="$SDDM_THEMES/lunaria/theme.conf"
PARTS="LUNARIA_ICONS GTK_THEME_FILES GTK_FLATPAK FIREFOX_THEME NOTIF_POPUPS APP_LAYOUTS SDDM UNION RESET_LAYOUT"

fail() { echo "$*" >&2; exit 1; }
# the app says these in its own language (Backend.qml)
fail_as() { local code="$1"; shift; echo "$*" >&2; exit "$code"; }
is_bool() { case "$1" in true|false) ;; *) fail "Use true or false" ;; esac; }
one_of() { # one_of VALUE CHOICE...
  local v="$1"; shift
  case " $* " in *" $v "*) ;; *) fail "Unknown value: $v (use one of: $*)" ;; esac
}
reconfigure_kwin() { if [ -n "$QDBUS" ]; then "$QDBUS" org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true; fi; }

# ------------------------------------------------------------ get
quote() { printf '"%s"' "$(printf '%s' "$1" | tr '\n\t' '  ' | sed 's/[\\"]/\\&/g')"; }
flag() { if [ "$1" = true ] || [ "$1" = 1 ]; then printf true; else printf false; fi; }

bar_state() {   # what only the running Plasma knows
  local out
  out="$(desktop_script '
var s = {};
panels().forEach(function (p) {
  var w = p.widgets("org.lunaria.activitybar");
  if (w.length === 0 || s.bar) return;
  s.bar = true;
  s.floating = p.floating === true;
  s.hide = p.hiding !== "none";
  w[0].currentConfigGroup = ["General"];
  s.appIcons = String(w[0].readConfig("appIcons", true)) !== "false";
  s.phonePill = String(w[0].readConfig("phonePill", true)) !== "false";
});
desktops().forEach(function (d) {
  if (d.screen < 0 || s.wallpaper !== undefined) return;
  s.wallpaper = "";
  if (d.wallpaperPlugin !== "org.lunaria.dynamic") return;
  d.currentConfigGroup = ["Wallpaper", "org.lunaria.dynamic", "General"];
  s.wallpaper = String(d.readConfig("Set", "Arc"));
  s.corners = String(d.readConfig("RoundCorners", false)) === "true";
});
print(JSON.stringify(s));')"
  case "$out" in '{'*'}') printf '%s' "$out" ;; *) printf '{}' ;; esac
}

mode_now() {
  if [ "$(kread --file kdeglobals --group KDE --key AutomaticLookAndFeel)" = true ]; then echo auto
  elif [ "$(kread --file kdeglobals --group KDE --key LookAndFeelPackage)" = org.lunaria.desktop.dark ]; then echo dark
  else echo light; fi
}
# Plasma 6.0 does not read the lock screen from the package that Lunaria changes
has_lock_screen() { ! plasmashell --version 2>/dev/null | grep -qE ' 6\.0(\.|$)'; }
# the automatic mode came with Plasma 6.5, and --keep-auto with it
has_auto_mode() { plasma-apply-lookandfeel --help 2>/dev/null | grep -q -- --keep-auto; }

clock_now() { cat "$CONF/lunaria-clock-style" 2>/dev/null || echo bold; }
accent_now() { look_get Accent blue; }

# login_state: none (no Lunaria login screen), same or different
login_state() {
  local accent
  [ -r "$SDDM_THEME_CONF" ] || { echo none; return 0; }
  accent="$(look_accent_now)"
  if grep -qix "accent=$accent" "$SDDM_THEME_CONF" && grep -qx "clockStyle=$(clock_now)" "$SDDM_THEME_CONF"; then echo same
  else echo different; fi
}

get() {
  local switcher v sep="" motion kvantum=false accent
  accent="$(look_hex "$(accent_now)")"; accent="${accent:-$(look_hex blue)}"
  switcher="$(kread --file kwinrc --group TabBox --key LayoutName)"
  motion="$(cat "$CONF/lunaria-motion" 2>/dev/null || echo full)"
  case "$(kread --file kdeglobals --group KDE --key widgetStyle)" in kvantum*) kvantum=true ;; esac
  printf '{"version": %s, "mode": "%s", "hasAuto": %s, "accent": %s, "accentHex": "%s", ' \
    "$(quote "$(cat "$HERE/VERSION" 2>/dev/null || true)")" "$(mode_now)" "$(has_auto_mode && echo true || echo false)" \
    "$(quote "$(accent_now)")" "$(look_accent_now)"
  # behind white words
  printf '"accentFill": "%s", ' "$(look_shade "$accent" light 2)"
  printf '"kdeAccent": %s, "glass": "%s", "density": "%s", "kvantum": %s, "logo": %s, "motion": "%s", "clock": "%s", ' \
    "$(quote "$(kread --file kdeglobals --group General --key AccentColor)")" \
    "$(look_get Glass standard)" "$(look_get Density standard)" "$kvantum" "$(quote "$(look_get Logo sparkle)")" "$motion" "$(clock_now)"
  printf '"switcher": %s, "desktopPill": %s, "login": "%s", "home": %s, ' \
    "$([ "$switcher" = "$SWITCHER" ] && echo true || echo false)" \
    "$([ "$(kread --file kwinrc --group Plugins --key "${DESKTOP_OSD}Enabled")" = false ] && echo false || echo true)" \
    "$(login_state)" "$(quote "$HERE")"
  printf '"picker": %s, "union": %s, "lockClock": %s, ' "$(have kdialog && echo true || echo false)" \
    "$({ have union-styletool || [ "$UNION" = 1 ]; } && echo true || echo false)" "$(has_lock_screen && echo true || echo false)"
  printf '"updateCheck": %s, "newVersion": %s, ' "$(flag "$UPDATE_CHECK")" "$(quote "$(known_version)")"
  printf '"parts": {'
  for v in $PARTS; do printf '%s"%s": %s' "$sep" "$v" "$(flag "${!v}")"; sep=", "; done
  printf '}, "live": %s}\n' "$(bar_state)"
}

# ------------------------------------------------------------ set
look_save() { # look_save KEY VALUE DEFAULT
  if [ "$2" = "$3" ]; then k --file "$LUNARIA_RC" --group Look --key "$1" --delete
  else k --file "$LUNARIA_RC" --group Look --key "$1" "$2"; fi
}

# rewrite the files, then make the running programs read them
look_refresh() {
  local scheme
  look_originals
  look_apply
  scheme="$(kread --file kdeglobals --group General --key ColorScheme)"
  case "$scheme" in
    LunariaLight|LunariaDark)
      # the tool does nothing for the scheme in use: make it look like another
      k --file kdeglobals --group General --key ColorScheme LunariaRefresh
      plasma-apply-colorscheme "$scheme" >/dev/null 2>&1 || true
      if [ "$(kread --file kdeglobals --group General --key ColorScheme)" = LunariaRefresh ]; then
        k --file kdeglobals --group General --key ColorScheme "$scheme"
      fi ;;
  esac
  echo restart
}

set_mode() {
  one_of "$1" light dark auto
  if [ "$1" = auto ]; then
    has_auto_mode || fail_as 10 "The automatic mode needs Plasma 6.5 or newer."
    k --notify --file kdeglobals --group KDE --key AutomaticLookAndFeel --type bool true
  else
    k --notify --file kdeglobals --group KDE --key AutomaticLookAndFeel --type bool false
    plasma-apply-lookandfeel -a "org.lunaria.desktop$([ "$1" = dark ] && echo .dark || true)" >/dev/null 2>&1
  fi
}

set_density() {
  local units
  one_of "$1" compact standard roomy
  look_save Density "$1" standard
  # 2.5 is the height of a first install, before the font of Lunaria is in use
  case "$1" in compact) units=2.2 ;; roomy) units=2.9 ;; *) units=2.5 ;; esac
  plasma_script "panels().forEach(function (p) {
    if (p.widgets('org.lunaria.activitybar').length > 0) p.height = Math.round(gridUnit * $units); });" || true
  look_refresh >/dev/null
}

set_bar() { # set_bar JAVASCRIPT: "p" is the bar, "w" its Activity Bar
  plasma_script "panels().forEach(function (p) {
    var w = p.widgets('org.lunaria.activitybar')[0];
    if (!w) return;
    w.currentConfigGroup = ['General'];
    $1 });" || fail_as 11 "Plasma did not answer."
}
set_wallpaper() { # set_wallpaper JAVASCRIPT: "d" is a desktop
  plasma_script "desktops().forEach(function (d) {
    $1
    d.reloadConfig(); });" || fail_as 11 "Plasma did not answer."
}

set_switcher() {
  local group name="$SWITCHER"
  if [ "$1" = false ]; then name=thumbnail_grid; fi
  for group in TabBox TabBoxAlternative; do k --file kwinrc --group "$group" --key LayoutName "$name"; done
  _switcher_in_themes "$name"
  reconfigure_kwin
}

set_part() { # set_part VARIABLE true|false: for the next update
  local v
  is_bool "$2"
  for v in $PARTS; do
    if [ "$v" = "$1" ]; then
      printf -v "$v" '%s' "$([ "$2" = true ] && echo 1 || echo 0)"
      save_options; return 0
    fi
  done
  fail "Unknown part: $1 (use one of: $PARTS)"
}

set_one() {
  case "$1" in
    mode) set_mode "$2" ;;
    accent)
      [ -n "$(look_hex "$2")" ] || fail "Unknown colour: $2 (a name, or #RRGGBB)"
      look_save Accent "$2" blue
      # an accent of System Settings would win over this one
      k --file kdeglobals --group General --key AccentColor --delete
      k --file kdeglobals --group General --key accentColorFromWallpaper --delete
      look_refresh ;;
    glass)
      one_of "$2" clear standard solid
      look_save Glass "$2" standard
      look_refresh ;;
    density) set_density "$2" ;;
    logo) "$HERE/set-logo.sh" "$2" --no-reload >/dev/null; echo restart ;;
    motion) "$HERE/set-motion.sh" "$2" >/dev/null; echo restart ;;
    clock) "$HERE/set-clock-style.sh" "$2" --no-sddm >/dev/null ;;
    bar-floating) is_bool "$2"; set_bar "p.floating = $2;" ;;
    bar-hide) is_bool "$2"; set_bar "p.hiding = $2 ? 'dodgewindows' : 'none';" ;;
    app-icons) is_bool "$2"; set_bar "w.writeConfig('appIcons', $2); w.reloadConfig();" ;;
    phone-pill) is_bool "$2"; set_bar "w.writeConfig('phonePill', $2); w.reloadConfig();" ;;
    wallpaper)
      one_of "$2" Arc Dunes Silk Halo Clouds
      set_wallpaper "d.wallpaperPlugin = 'org.lunaria.dynamic';
        d.currentConfigGroup = ['Wallpaper', 'org.lunaria.dynamic', 'General']; d.writeConfig('Set', '$2');" ;;
    corners)
      is_bool "$2"
      set_wallpaper "if (d.wallpaperPlugin !== 'org.lunaria.dynamic') return;
        d.currentConfigGroup = ['Wallpaper', 'org.lunaria.dynamic', 'General']; d.writeConfig('RoundCorners', $2);" ;;
    switcher) is_bool "$2"; set_switcher "$2" ;;
    desktop-pill)
      is_bool "$2"
      k --file kwinrc --group Plugins --key "${DESKTOP_OSD}Enabled" "$2"
      reconfigure_kwin ;;
    update-check)
      is_bool "$2"
      UPDATE_CHECK="$([ "$2" = true ] && echo 1 || echo 0)"
      save_options ;;
    part:*) set_part "${1#part:}" "$2" ;;
    *) fail "Unknown setting: $1" ;;
  esac
}

# ------------------------------------------------------------ the rest
login_screen() {
  local accent conf="$TMP/theme.conf"
  [ -r "$SDDM_THEME_CONF" ] || fail "The Lunaria login screen is not installed."
  accent="$(look_accent_now)"
  sed -e "s/^accent=.*/accent=$accent/" -e "s/^clockStyle=.*/clockStyle=$(clock_now)/" "$SDDM_THEME_CONF" > "$conf"
  if [ -t 0 ] && have sudo; then sudo install -m 644 "$conf" "$SDDM_THEME_CONF"
  elif have pkexec; then pkexec install -m 644 "$conf" "$SDDM_THEME_CONF"
  else fail_as 12 "pkexec is missing: run this command in a terminal."; fi
}

# The last update or installation started from the app, for "status":
# "running PID", "ok" or "failed CODE", then its name.
JOB="$DATA/lunaria/job"
in_terminal() { # in_terminal NAME COMMAND...: a window that stays open at the end
  local name="$1" line; shift
  # closing the window stops the command: the trap runs once it has cleaned up
  # shellcheck disable=SC2016
  line='job="$1" name="$2"; shift 2; code=129
    end() { if [ "$code" = 0 ]; then echo "ok $name"; else echo "failed $code $name"; fi > "$job"; }
    trap "exit 129" HUP TERM; trap end EXIT
    trap "" INT   # Ctrl+C stops the command, not this window
    echo "running $$ $name" > "$job"
    (trap - INT; exec "$@"); code=$?; end; trap - EXIT
    echo; [ "$code" = 0 ] || echo "It stopped with an error ($code)."
    printf "Press Enter to close this window. "; read -r _'
  # Started from a notification, the window belongs to Plasma, and systemd would
  # close it with Plasma, which restarts during an update: give it its own place.
  local own=()
  if have systemd-run && systemd-run --user --scope --collect --quiet true >/dev/null 2>&1; then
    own=(systemd-run --user --scope --collect --quiet --slice=app.slice)
  fi
  set -- bash -c "$line" lunaria "$JOB" "$name" "$@"
  if have konsole; then set -- konsole --hide-menubar -e "$@"
  elif have x-terminal-emulator; then set -- x-terminal-emulator -e "$@"
  elif have xterm; then set -- xterm -e "$@"
  else fail_as 13 "No terminal was found."; fi
  mkdir -p "${JOB%/*}"
  echo "starting $(date +%s) $name" > "$JOB"
  setsid -f ${own[@]+"${own[@]}"} "$@" >/dev/null 2>&1 </dev/null
}
# status: {"job": update|apply|"", "state": running|ok|failed|"", "version": ...}
status() {
  local state="" value="" name="" rest
  if [ -r "$JOB" ]; then read -r state value name rest < "$JOB" || true; fi
  case "$state" in
    running) if ! kill -0 "$value" 2>/dev/null; then state=failed; fi ;;   # the computer was turned off
    starting) if [ $(($(date +%s) - value)) -lt 20 ]; then state=running; else state=failed; fi ;;
    ok) name="$value" ;;
    failed) ;;
    *) state=""; name="" ;;
  esac
  printf '{"job": %s, "state": "%s", "version": %s}\n' "$(quote "$name")" "$state" "$(quote "$(cat "$HERE/VERSION" 2>/dev/null || true)")"
}
update() {
  # the button of a notification can come after the one of the app
  case "$(status)" in *'"state": "running"'*) return 0 ;; esac
  local script="$DATA/lunaria/update.sh"
  mkdir -p "${script%/*}"
  # get.sh replaces the folder it is in
  cp -f "$HERE/get.sh" "$script"
  case "$(cat "$HERE/VERSION" 2>/dev/null)" in
    dev*) in_terminal update bash "$script" --install --dev ;;
    *) in_terminal update bash "$script" --install ;;
  esac
}
latest() {
  curl -fsS --max-time 15 https://api.github.com/repos/noamroger/LunariaKde/releases/latest \
    | sed -n 's/.*"tag_name": *"v\{0,1\}\([^"]*\)".*/\1/p' | head -1
}

# The daily check. NEWS holds when GitHub last answered, the version it gave, and
# the last version announced: each one is announced once.
NEWS="$DATA/lunaria/update-check"
is_version() { [[ "$1" =~ ^[0-9]+(\.[0-9]+)+$ ]]; }
newer() { [ "$1" != "$2" ] && [ "$(printf '%s\n%s\n' "$1" "$2" | sort -V | tail -1)" = "$1" ]; }
known_version() { # the newer version that the last check found, if any
  local found="" mine
  mine="$(cat "$HERE/VERSION" 2>/dev/null || true)"
  if [ -r "$NEWS" ]; then read -r _ found _ < "$NEWS" || true; fi
  if is_version "$found" && is_version "$mine" && newer "$found" "$mine"; then printf '%s' "$found"; fi
}
news() {
  local checked=0 found=- announced=- now answer version age
  # a development version has no newer release to wait for
  if [ "$UPDATE_CHECK" = 0 ] || ! is_version "$(cat "$HERE/VERSION" 2>/dev/null)"; then return 0; fi
  mkdir -p "${NEWS%/*}"
  # one bar per screen can ask at the same time
  exec 9> "$NEWS.lock"
  if have flock; then flock -n 9 || return 0; fi
  if [ -r "$NEWS" ]; then read -r checked found announced < "$NEWS" || true; fi
  [[ "$checked" =~ ^[0-9]+$ ]] || checked=0
  now="$(date +%s)"; age=$((now - checked))
  # 20 hours: a computer used at the same time each day is checked each day
  if [ "$age" -ge 0 ] && [ "$age" -lt 72000 ]; then return 0; fi
  # no answer: the bar asks again in an hour
  answer="$(latest 2>/dev/null)" || return 0
  is_version "$answer" || return 0
  found="$answer"
  echo "$now $found ${announced:--}" > "$NEWS"
  version="$(known_version)"
  if [ -z "$version" ] || [ "$version" = "$announced" ]; then return 0; fi
  case "$(status)" in *'"state": "running"'*) return 0 ;; esac
  echo "$now $found $version" > "$NEWS"
  echo "$version"
}

open_page() { # open_page KCM: a page of System Settings
  # the speed of the animations moved to its own page in Plasma 6.4
  if [ "$1" = kcm_animations ] && have kcmshell6 && ! kcmshell6 --list 2>/dev/null | grep -q '^kcm_animations '; then set -- kcm_workspace; fi
  if have systemsettings; then setsid -f systemsettings "$1" >/dev/null 2>&1 </dev/null
  else fail_as 14 "System Settings is not installed."; fi
}

pick() { # pick accent|logo [TITLE]
  local value title="${2:-}"
  have kdialog || fail "kdialog is missing."
  case "$1" in
    accent) value="$(kdialog --title "${title:-Accent colour}" --getcolor --default "$(look_hex "$(accent_now)")" 2>/dev/null)" || return 0 ;;
    logo) value="$(kdialog --title "${title:-Launcher logo}" --getopenfilename "$HOME" "*.svg *.png" 2>/dev/null)" || return 0 ;;
    *) fail "Choose accent or logo" ;;
  esac
  if [ -n "$value" ]; then set_one "$1" "$value"; fi
}

case "${1:-}" in
  get) get ;;
  set) [ $# -eq 3 ] || fail "Usage: lunaria-settings.sh set KEY VALUE"; set_one "$2" "$3" ;;
  pick) pick "${2:-}" "${3:-}" ;;
  login) login_screen ;;
  restart) restart_shell ;;
  latest) latest ;;
  news) news ;;
  update) update ;;
  apply) in_terminal apply "$HERE/install.sh" ;;
  status) status ;;
  dismiss) rm -f "$JOB" ;;
  open) open_page "${2:-}" ;;
  *) sed -n '2,36p' "$0" ;;
esac

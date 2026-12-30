# shellcheck shell=bash
# Clock of the bar (plasmoids/org.lunaria.clock): keeps the settings of the
# clock it replaces, and the notification at the end of the timer.
packages apt qml6-module-org-kde-notifications
packages dnf kf6-knotifications
packages pacman knotifications
packages zypper kf6-knotifications-imports
CLOCK_CONF=plasma-org.kde.plasma.desktop-appletsrc
CLOCK_UNSET=__unset__

# clk_find PLUGIN: "containment applet" of the first widget of that kind
clk_find() {
  awk -v plugin="$1" '
    /^\[/ { n = 0; if (match($0, /^\[Containments\]\[[0-9]+\]\[Applets\]\[[0-9]+\]$/)) { gsub(/[^0-9]+/, " "); n = split($0, id, " ") } }
    n == 2 && $0 == "plugin=" plugin { print id[1], id[2]; exit }' "$CONF/$CLOCK_CONF" 2>/dev/null || true
}
# clk_read CONTAINMENT APPLET GROUP KEY
clk_read() {
  kread --file "$CLOCK_CONF" --group Containments --group "$1" --group Applets --group "$2" \
    --group Configuration --group "$3" --key "$4" --default "$CLOCK_UNSET"
}
CLOCK_SAVED=""      # the members of a JavaScript object
# clk_save KEY VALUE
clk_save() {
  [ "$2" != "$CLOCK_UNSET" ] || return 0
  CLOCK_SAVED+="${CLOCK_SAVED:+, }$1: \"$(printf '%s' "$2" | sed 's/[\\"]/\\&/g' | tr -d '\n')\""
}

clk_read_settings() {
  local c="" a="" key value
  read -r c a <<< "$(clk_find org.lunaria.clock)" || true
  if [ -n "$a" ]; then
    # every entry of contents/config/main.xml
    for key in $(grep -o 'entry name="[^"]*"' "$HERE/plasmoids/org.lunaria.clock/contents/config/main.xml" | cut -d'"' -f2); do
      clk_save "$key" "$(clk_read "$c" "$a" General "$key")"
    done
  else
    read -r c a <<< "$(clk_find org.kde.plasma.digitalclock)" || true
    if [ -n "$a" ]; then clk_from_plasma "$c" "$a"; fi
  fi
  # no city yet: the one of the weather widget
  case "$CLOCK_SAVED" in *weatherPlace*) return 0 ;; esac
  read -r c a <<< "$(clk_find org.lunaria.weather)" || true
  if [ -n "$a" ]; then
    clk_save weatherCities "$(clk_read "$c" "$a" General cities)"
    clk_save weatherCity "$(clk_read "$c" "$a" General currentCity)"
  fi
}
# clk_from_plasma CONTAINMENT APPLET: from Plasma's digital clock
clk_from_plasma() {
  local key value
  for key in enabledCalendarPlugins showWeekNumbers firstDayOfWeek showDate; do
    clk_save "$key" "$(clk_read "$1" "$2" Appearance "$key")"
  done
  value="$(clk_read "$1" "$2" Appearance selectedTimeZones)"
  if [ "$value" != "$CLOCK_UNSET" ]; then
    clk_save timeZones "$(printf '%s\n' "$value" | tr ',' '\n' | { grep -vx Local || true; } | paste -sd, -)"
  fi
  case "$(clk_read "$1" "$2" Appearance showSeconds)" in 2|true) clk_save showSeconds true ;; esac
  # Lunaria 1.8.5 and older set 24 hours and "ddd d" themselves: not a choice
  case "$(clk_read "$1" "$2" Appearance use24hFormat)" in
    0) clk_save hourFormat 1 ;;
    2) if [ "$UPGRADE" = 0 ]; then clk_save hourFormat 2; fi ;;
  esac
  value="$(clk_read "$1" "$2" Appearance customDateFormat)"
  if [ "$value" != "ddd d" ] && [ "$(clk_read "$1" "$2" Appearance dateFormat)" = custom ]; then
    clk_save dateFormat "$value"
  fi
}

clock_files() {
  local js escaped
  mkdir -p "$DATA/knotifications6"
  cp "$HERE/plasmoids/org.lunaria.clock/contents/notify/lunaria_clock.notifyrc" "$DATA/knotifications6/"
  clk_read_settings
  if [ -n "$CLOCK_SAVED" ]; then
    escaped="$(printf '%s' "$CLOCK_SAVED" | sed 's/[\\&|]/\\&/g')"
    for js in "$DATA"/plasma/look-and-feel/org.lunaria.desktop*/contents/layouts/org.kde.plasma.desktop-layout.js; do
      sed -i "s|^var savedClock = {};|var savedClock = {$escaped};|" "$js"
    done
    say "Keeping the settings of your clock."
  fi
}

clock_remove() {
  rm -f "$DATA/knotifications6/lunaria_clock.notifyrc" "$CONF/lunaria-clock.conf"
}

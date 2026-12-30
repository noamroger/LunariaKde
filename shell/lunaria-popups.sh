#!/bin/sh
# Who shows the notifications: Plasma's applet or the Lunaria ring.
#
#   lunaria-popups.sh off     turns Plasma's applet off in every system tray,
#                             only if a bar has the Lunaria ring. Plasma must
#                             then restart: until it does, the popups of an
#                             applet it had loaded still show
#   lunaria-popups.sh on      turns it back on
#   lunaria-popups.sh status  prints on or off
#   lunaria-popups.sh check   at login (~/.config/autostart): back on when the
#                             ring was removed or does not load, for example
#                             after a Plasma update, so notifications always show
set -u
QDBUS="$(command -v qdbus6 || command -v qdbus-qt6 || command -v qdbus || true)"
[ -n "$QDBUS" ] || exit 1
evaluate() { "$QDBUS" org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$1" 2>/dev/null; }

stock() {
  evaluate '
var want = "'"$1"'", on = want === "on", found = false, id = "org.kde.plasma.notifications", ring = false;
panels().forEach(function (p) { if (p.widgets("org.lunaria.notifications").length > 0) ring = true; });
function list(value) { return (Array.isArray(value) ? value : String(value || "").split(",")).filter(function (x) { return x !== ""; }); }
if (want === "status" || on || ring) panels().forEach(function (p) {
  p.widgets("org.kde.plasma.systemtray").forEach(function (tray) {
    var conf = tray;
    tray.currentConfigGroup = [];
    var inner = tray.readConfig("SystrayContainmentId", 0);   // Plasma 6.0 to 6.4
    if (inner && desktopById(inner)) conf = desktopById(inner);
    conf.currentConfigGroup = ["General"];
    if (want === "status") {
      if (list(conf.readConfig("extraItems", "")).indexOf(id) >= 0) found = true;
      return;
    }
    var known = list(conf.readConfig("knownItems", ""));
    if (known.indexOf(id) < 0) conf.writeConfig("knownItems", known.concat([id]));
    var enabled = list(conf.readConfig("extraItems", ""));
    if (on !== (enabled.indexOf(id) >= 0))
      conf.writeConfig("extraItems", on ? enabled.concat([id]) : enabled.filter(function (x) { return x !== id; }));
  });
});
if (want === "status") print(found ? "on" : "off");'
}

# "bars rings": Plasma is up once it has a bar
count() { evaluate 'var r = 0; panels().forEach(function (p) { r += p.widgets("org.lunaria.notifications").length; }); print(panels().length + " " + r);'; }
served() { "$QDBUS" org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus.NameHasOwner org.freedesktop.Notifications 2>/dev/null; }

case "${1:-}" in
  on|off|status) stock "$1" ;;
  check)
    bars=0; rings=0; i=0
    while [ "$i" -lt 60 ]; do
      answer="$(count)"
      case "$answer" in *[0-9]" "[0-9]*) bars="${answer% *}"; rings="${answer#* }" ;; esac
      [ "$bars" -gt 0 ] && break
      i=$((i + 1)); sleep 1
    done
    [ "$bars" -gt 0 ] || exit 0
    if [ "$rings" -gt 0 ]; then
      i=0
      while [ "$i" -lt 20 ]; do
        [ "$(served)" = true ] && exit 0
        i=$((i + 1)); sleep 1
      done
      echo "The Lunaria notifications did not load: Plasma's are back." >&2
    fi
    stock on
    ;;
  *) echo "Usage: ${0##*/} on|off|status|check" >&2; exit 1 ;;
esac

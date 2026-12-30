# shellcheck shell=bash
# Lunaria widgets (every folder of plasmoids/), pinned apps and system tray.
config_files plasma-org.kde.plasma.desktop-appletsrc plasmashellrc

widgets_fetch() {
  local url
  # Plasmusic Toolbar: the music pill when the Lunaria one cannot be used
  if [ ! -d "$HERE/plasmoids/org.lunaria.activitybar" ] && can_download && have kpackagetool6 && ! kpackagetool6 -t Plasma/Applet -s plasmusic-toolbar >/dev/null 2>&1; then
    say "Plasmusic Toolbar music widget…"
    url="$(curl -fsSL https://api.github.com/repos/ccatterina/plasmusic-toolbar/releases/latest 2>/dev/null \
          | grep -o '"browser_download_url": *"[^"]*\.plasmoid"' | head -1 | cut -d'"' -f4 || true)"
    if [ -n "$url" ] && curl -fsSL "$url" -o "$TMP/plasmusic.plasmoid"; then
      kpackagetool6 -t Plasma/Applet -i "$TMP/plasmusic.plasmoid" >/dev/null || warn "Widget not installed: using Plasma's media player."
    else
      warn "Widget not found: using Plasma's media player."
    fi
  fi
}

# An update sets the bar up again: these two bring back how you had set it (its
# height, its edge, floating or hiding) and the settings of the Lunaria
# widgets. The clock has its own way (52-clock.sh).
WIDGETS_KEPT=""
_widgets_read() {
  if [ "$KEEP" = 0 ] || [ "$UPGRADE" = 0 ] || [ "$RESET_LAYOUT" = 0 ]; then return 0; fi
  WIDGETS_KEPT="$(desktop_script '
var kept = null;
panels().forEach(function (p) {
  if (kept || p.widgets("org.lunaria.activitybar").length === 0) return;
  kept = { bar: { location: p.location, height: p.height, floating: p.floating, hiding: p.hiding }, widgets: {} };
  p.widgets().forEach(function (w) {
    if (w.type.indexOf("org.lunaria.") !== 0 || w.type === "org.lunaria.clock" || kept.widgets[w.type]) return;
    var values = {};
    w.currentConfigGroup = ["General"];
    w.configKeys.forEach(function (k) {
      var v = w.readConfig(k);
      values[k] = Array.isArray(v) ? v : String(v);
    });
    kept.widgets[w.type] = values;
  });
});
if (kept) print(JSON.stringify(kept));')"
  case "$WIDGETS_KEPT" in '{'*'}') ;; *) WIDGETS_KEPT="" ;; esac
}
_widgets_restore() {
  if [ -z "$WIDGETS_KEPT" ]; then return 0; fi
  plasma_script "var kept = $WIDGETS_KEPT;"'
var lists = ["favorites", "hiddenApplications"];   // a list must be written as one
panels().forEach(function (p) {
  if (p.widgets("org.lunaria.activitybar").length === 0) return;
  for (var k in kept.bar) if (p[k] !== kept.bar[k]) p[k] = kept.bar[k];
  for (var type in kept.widgets) p.widgets(type).forEach(function (w) {
    w.currentConfigGroup = ["General"];
    for (var k in kept.widgets[type]) {
      var v = kept.widgets[type][k];
      w.writeConfig(k, lists.indexOf(k) >= 0 && !Array.isArray(v) && v !== "" ? v.split(",") : v);
    }
    w.reloadConfig();
  });
});' || warn "The settings of your bar were not kept."
}

widgets_files() {
  _widgets_read
  local w js launchers="" escaped
  for w in "$HERE"/plasmoids/*/; do
    [ -d "$DATA/plasma/plasmoids/$(basename "$w")" ] || RESTART_SHELL=1
  done
  copy_dirs "$HERE/plasmoids" "$DATA/plasma/plasmoids"

  # Pinned taskbar apps survive a reinstall: uninstall.sh saves them to
  # lunaria-launchers; when installing over Lunaria, the current pins are used.
  if [ -s "$CONF/lunaria-launchers" ]; then
    launchers="$(head -1 "$CONF/lunaria-launchers")"
  elif [ "$UPGRADE" = 1 ]; then
    launchers="$(read_launchers)"
  fi
  if [ -n "$launchers" ]; then
    escaped="$(printf '%s' "$launchers" | sed 's/[\\"&|]/\\&/g')"
    for js in "$DATA"/plasma/look-and-feel/org.lunaria.desktop*/contents/layouts/org.kde.plasma.desktop-layout.js; do
      sed -i "s|^var savedLaunchers = \"\";|var savedLaunchers = \"$escaped\";|" "$js"
    done
    say "Keeping your pinned taskbar apps."
  fi
}

widgets_apply() {
  [ -n "$QDBUS" ] || return 0
  _widgets_restore
  # System tray: hide the system icons the Lunaria pills replace, also in kept
  # layouts and in bars set up by Lunaria 1.8.2 and older (on Plasma 6.0 to 6.4
  # the tray keeps its settings in a containment of its own, which they missed).
  # tools/layout.d/50-system-tray.js has the same list, for new layouts.
  say "System tray: hiding the icons the Lunaria pills replace…"
  plasma_script '
var hidden = ["org.kde.plasma.networkmanagement", "org.kde.plasma.battery",
  "org.kde.plasma.mediacontroller", "org.kde.plasma.bluetooth", "org.kde.plasma.volume",
  "org.kde.plasma.notifications", "org.kde.plasma.clipboard", "org.kde.plasma.devicenotifier",
  "org.kde.plasma.keyboardlayout", "org.kde.plasma.keyboardindicator",
  "org.kde.plasma.cameraindicator", "org.kde.plasma.manage-inputmethod", "org.kde.kscreen",
  "org.kde.plasma.brightness", "org.kde.plasma.printmanager"];
panels().forEach(function (p) {
  if (p.widgets("org.lunaria.activitybar").length === 0) return;
  p.widgets("org.kde.plasma.systemtray").forEach(function (tray) {
    var conf = tray;
    tray.currentConfigGroup = [];
    var id = tray.readConfig("SystrayContainmentId", 0);
    if (id) { var inner = desktopById(id); if (inner) conf = inner; }
    conf.currentConfigGroup = ["General"];
    conf.writeConfig("hiddenItems", hidden);
    conf.writeConfig("shownItems", []);
  });
});' || warn "Could not hide the system tray icons: they stay in the bar."
}

widgets_remove() {
  rm -rf "$DATA"/plasma/plasmoids/org.lunaria.*
}

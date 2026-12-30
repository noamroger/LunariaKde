# shellcheck shell=bash
# Notifications (the popups of the org.lunaria.notifications widget) and the
# volume and brightness pill, both in place of Plasma's.
#
# Popups: Plasma's applet, in the system tray, is turned off where the Lunaria
# ring is in a bar. The ring stays quiet while that applet is still there, so
# at any time one of the two shows the popups, never both.
#
# A check at each login (shell/lunaria-popups.sh) turns Plasma's back on when
# the ring was removed or does not load.
#
# Pill: Plasma finds shell/contents/osd first through QML_IMPORT_PATH, set at
# login. Without it (or if a Plasma update changes how it is loaded), Plasma
# falls back to its own.
NOTIF_POPUPS=1
NOTIF_RESTART=0
NOTIF_STOCK=off   # Plasma's applet when the installation starts
NOTIF_QML="$DATA/lunaria-qml"
NOTIF_CHECK="$DATA/lunaria/lunaria-popups.sh"
NOTIF_AUTOSTART="$CONF/autostart/lunaria-popups.desktop"
add_flag --no-notifications NOTIF_POPUPS 0 "keep Plasma's notification popups and volume indicator"
remember NOTIF_POPUPS

notifications_fetch() {   # before the widgets are copied
  local ui="$DATA/plasma/plasmoids/org.lunaria.notifications/contents/ui"
  if [ ! -d "$ui/service" ]; then NOTIF_RESTART=1; fi
  if [ "$NOTIF_POPUPS" = 1 ] && [ ! -d "$NOTIF_QML" ]; then NOTIF_RESTART=1; fi
  if shell_running; then NOTIF_STOCK="$(set_stock_popups status)" || NOTIF_STOCK=on; fi
}

notifications_files() {
  local osd="$NOTIF_QML/org/kde/plasma/workspace/osd" env="$CONF/plasma-workspace/env"
  rm -rf "$NOTIF_QML"; rm -f "$env/lunaria-qml.sh" "$NOTIF_CHECK" "$NOTIF_AUTOSTART"
  if [ "$NOTIF_POPUPS" = 1 ]; then
    mkdir -p "$osd" "$env"
    cp -R "$HERE/shell/contents/osd/." "$osd/"
    cp -f "$HERE/shell/lunaria-qml.sh" "$env/"
    mkdir -p "${NOTIF_CHECK%/*}" "${NOTIF_AUTOSTART%/*}"
    cp -f "$HERE/shell/lunaria-popups.sh" "$NOTIF_CHECK"
    cat > "$NOTIF_AUTOSTART" <<EOF
[Desktop Entry]
Type=Application
Name=Lunaria notification check
Comment=Turns Plasma's notification popups back on if Lunaria's do not load
Exec=sh "$NOTIF_CHECK" check
Icon=preferences-desktop-notification-bell
OnlyShowIn=KDE;
NoDisplay=true
EOF
    # shellcheck source=../shell/lunaria-qml.sh
    . "$env/lunaria-qml.sh"
    if have systemctl; then systemctl --user import-environment QML_IMPORT_PATH >/dev/null 2>&1 || true; fi
  else
    rm -rf "$SHELL_OVERLAY/contents/osd"
  fi
  # a running Plasma must load the new widget before its own popups go away
  if [ "$NOTIF_RESTART" = 1 ]; then RESTART_SHELL=1; fi
}

set_stock_popups() { sh "$HERE/shell/lunaria-popups.sh" "$1"; }   # on|off

notifications_finish() {
  local restart=0
  shell_running || return 0
  # the global theme only restarts Plasma when it also resets the bar
  if [ "$NOTIF_RESTART" = 1 ] && [ "$RESET_LAYOUT" = 0 ]; then restart=1; fi
  if [ "$NOTIF_POPUPS" = 1 ]; then
    set_stock_popups off || warn "Plasma keeps its own notification popups."
    # its popups outlive the applet: without a restart, both would show
    if [ "$NOTIF_STOCK" != off ] && [ "$(set_stock_popups status)" = off ]; then restart=1; fi
  else
    set_stock_popups on || true
  fi
  if [ "$restart" = 1 ]; then restart_shell; fi
}

notifications_remove() {
  local rc="$CONF/plasma-org.kde.plasma.desktop-appletsrc"
  rm -rf "$NOTIF_QML"
  rm -f "$CONF/plasma-workspace/env/lunaria-qml.sh" "$NOTIF_CHECK" "$NOTIF_AUTOSTART"
  rmdir "${NOTIF_CHECK%/*}" 2>/dev/null || true
  # the restored settings may come from Lunaria: turn Plasma's popups back on
  if grep -qs '^knownItems=.*org\.kde\.plasma\.notifications' "$rc"; then
    if shell_running; then
      for _ in $(seq 20); do set_stock_popups on && break; sleep 0.5; done
    else
      sed -i '/^extraItems=/{/org\.kde\.plasma\.notifications/!s/$/,org.kde.plasma.notifications/}' "$rc"
    fi
  fi
}

#!/bin/bash
# In the container: shots.sh shell|apps|gtk|session|all, pictures /w/out/$PFX-<name>.png
O=/w/out/$PFX
W=${RES%x*}; H=${RES#*x}; bar=$((H - 32))
xdotool() { DISPLAY=$SCREEN command xdotool "$@"; }
s() { /testenv/grab.sh "$O-$1.png"; }
click() { xdotool mousemove "$1" "$2" click "${3:-1}"; }
esc() { xdotool key Escape; sleep .6; }
accel() { qdbus6 org.kde.kglobalaccel "/component/$1" org.kde.kglobalaccel.Component.invokeShortcut "$2"; }

shell_shots() {
  s desktop
  accel plasmashell "activate application launcher"; sleep 2.5; s index; accel plasmashell "activate application launcher"; sleep .8
  qdbus6 org.kde.plasmashell /org/kde/osdService org.kde.osdService.volumeChanged 62; sleep .7; s osd; sleep 2
  accel kwin Overview; sleep 2; s overview; accel kwin Overview; sleep 1
  qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.toggleWidgetExplorer; sleep 6; s widgets
  qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.toggleWidgetExplorer; sleep 1
  notify-send -t 4000 -a Files -i folder "Extraction finished" "backup.zip has been successfully extracted." ; sleep 1.5; s notif; sleep 4
  (dolphin ~ >/dev/null 2>&1 &); (kcalc >/dev/null 2>&1 &); sleep 4.5
  xdotool keydown alt; xdotool key Tab; sleep 1.5; s alttab; xdotool keyup alt; sleep .5
  xdotool mousemove 166 $bar; sleep 1.8; s thumb; xdotool click 3; sleep 1.2; s ctxtask; esc
  pkill -x dolphin; pkill -x kcalc; sleep .5
  click $((W - 150)) $bar; sleep 2.2; s clock; esc
  click $((W - 225)) $bar; sleep 2; s status; esc
  click $((W - 46)) $bar; sleep 2; s notifications; esc
  click 300 $((H * 5 / 9)) 3; sleep 1.2; s ctxdesk; esc
  click 700 $bar 3; sleep 1.2; s ctxpanel; esc
}

app() { # app NAME COMMAND...
  local n=$1 p; shift
  setsid "$@" >"/tmp/app-$n.log" 2>&1 & p=$!
  sleep 5; s "$n"; kill -- -$p 2>/dev/null; pkill -x "$1"; sleep .6
}
app_shots() {
  app dolphin dolphin "$HOME"
  app kate kate "$HOME/Documents/notes.txt"
  app gwenview gwenview "$HOME/Pictures/shot.png"
  app konsole konsole
  app settings systemsettings kcm_lookandfeel
  app sysmon plasma-systemmonitor
  app discover plasma-discover
  app okular okular
  app filedialog kdialog --getopenfilename "$HOME"
  app msgbox kdialog --warningyesno "Delete this file?"
  app kcalc kcalc
  (krunner >/dev/null 2>&1 &); sleep 1; accel krunner _launch; sleep 1.5; xdotool type dol; sleep 2; s krunner; esc; pkill -x krunner
}

gtk_shots() {
  app gtk3 gtk3-widget-factory
  app gtk4 gtk4-widget-factory
  app adwaita adwaita-1-demo
  app gnome-calculator gnome-calculator
  app gnome-text-editor gnome-text-editor
}

session_shots() {
  local g l
  g=$(find /usr/lib -name ksmserver-logout-greeter | head -1); ("$g" --windowed >/tmp/logout.log 2>&1 &); sleep 4; s logout; pkill -f ksmserver-logout
  l=$(find /usr/lib -name kscreenlocker_greet | head -1); ("$l" --testing >/tmp/lock.log 2>&1 &); sleep 5; s lock
  xdotool key a; sleep 1.5; s lock-active
  pkill -f kscreenlocker_greet; sleep .5
}
case "$1" in
  shell) shell_shots ;; apps) app_shots ;; gtk) gtk_shots ;; session) session_shots ;;
  *) shell_shots; app_shots; gtk_shots; session_shots ;;
esac

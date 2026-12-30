#!/bin/bash
# In the container: checks that each notification is shown once and none is
# lost, also when Plasma restarts. One popup is one window of plasmashell.
#   testenv.sh run NAME /testenv/notifications.sh
xdotool() { DISPLAY=$SCREEN command xdotool "$@"; }
bad=0
check() { # check LABEL EXPECTED ACTUAL
  if [ "$2" = "$3" ]; then echo "ok   $1 ($3)"; else echo "FAIL $1: expected $2, got $3"; bad=$((bad + 1)); fi
}
closed=/tmp/closed.log; sent=/tmp/sent.log; : > $closed; : > $sent
watch() {
  stdbuf -oL dbus-monitor --session "type='signal',interface='org.freedesktop.Notifications',member='NotificationClosed'" 2>/dev/null \
    | sed -un '/member=NotificationClosed/ { n; s/^ *uint32 //p }' >> $closed &
}
send() { notify-send -p -t "${T:-1500}" -a "${APP:-Test}" "$@" >> $sent; }
owner() { busctl --user status org.freedesktop.Notifications 2>/dev/null | sed -n 's/^PID=//p'; }
script() { qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$1"; }
start_plasma() { (setsid plasmashell >/tmp/plasmashell.log 2>&1 &); }
ready() { for _ in $(seq 60); do [ -n "$(owner)" ] && return; sleep .25; done; }
finished() { for _ in $(seq 48); do [ "$(sort -u $closed | wc -l)" -ge "$1" ] && break; sleep .25; done; sleep 1; }
xdotool mousemove 300 300
watch; sleep .5

check "server is plasmashell" "$(pgrep -x plasmashell)" "$(owner)"
stock=$(script 'panels().forEach(function (p) { p.widgets("org.kde.plasma.systemtray").forEach(function (t) {
  t.currentConfigGroup = []; var i = t.readConfig("SystrayContainmentId", 0); var c = i ? desktopById(i) : t;
  c.currentConfigGroup = ["General"]; print(String(c.readConfig("extraItems", "")).indexOf("org.kde.plasma.notifications") >= 0); }); })')
check "Plasma's own popups are off" false "$stock"

popups() { # windows of the notification type on screen (X11)
  local n=0 w
  for w in $(xdotool search --onlyvisible --class plasmashell); do
    if DISPLAY=$SCREEN xprop -id "$w" _NET_WM_WINDOW_TYPE | grep -q '_NOTIFICATION'; then n=$((n + 1)); fi
  done
  echo $n
}
if [ "$XDG_SESSION_TYPE" = x11 ]; then
  T=2500 send "One" "text"; sleep 1.2; check "one notification, one popup" 1 "$(popups)"
  finished 1; check "it leaves on time" 0 "$(popups)"
fi

: > $closed; : > $sent
for i in $(seq 9); do send "Burst $i" "text"; done
[ "$XDG_SESSION_TYPE" = x11 ] && { sleep .4; check "burst of 9: four popups at once" 4 "$(popups)"; }
finished 9
check "burst of 9: sent" 9 "$(sort -u $sent | wc -l)"
check "burst of 9: each closed once" 9 "$(wc -l < $closed)"
check "burst of 9: same ones" "" "$(comm -3 <(sort -u $sent) <(sort -u $closed))"

: > $closed; : > $sent
T=60000 send "Before the restart" "text"
pkill -x plasmashell; sleep .3
pids=(); for i in 1 2 3; do send "During $i" "text" & pids+=($!); done
start_plasma; sleep .2
for i in 4 5; do send "During $i" "text" & pids+=($!); done
ready
for i in 1 2 3; do send "After $i" "text"; done
wait "${pids[@]}"
finished 8
check "restart: all delivered" 9 "$(wc -l < $sent)"
check "restart: 8 shown and closed once" 8 "$(wc -l < $closed)"
check "still one server" "$(pgrep -x plasmashell)" "$(owner)"
grep -E 'org.lunaria.notifications|workspace/osd' /tmp/plasmashell.log | grep -v 'LUNDBG' | sort -u | head
mapfile -t pids < <(jobs -p); kill "${pids[@]}" 2>/dev/null
echo "$bad failed"; [ $bad = 0 ]

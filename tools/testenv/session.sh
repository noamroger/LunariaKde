#!/bin/bash
# In the container, as user lun: session.sh [install.sh options]
# TYPE=x11|wayland, RES=WIDTHxHEIGHT
export HOME=/home/lun SHELL=/bin/bash LANG=C.UTF-8 LC_ALL=C.UTF-8
if [ -n "${LANGUAGE:-}" ]; then
  unset LC_ALL
  LANG="$(locale -a | grep -i "^${LANGUAGE}_.*utf" | head -1)"; export LANG LANGUAGE
else
  unset LANGUAGE
fi
export XDG_CURRENT_DESKTOP=KDE KDE_FULL_SESSION=true KDE_SESSION_VERSION=6 XDG_MENU_PREFIX=plasma-
export XDG_SESSION_TYPE=$TYPE XDG_RUNTIME_DIR=/tmp/run-lun
# without a graphics card KWin skips the animations unless it is told not to
export KWIN_COMPOSE=O2 LIBGL_ALWAYS_SOFTWARE=1 KWIN_EFFECTS_FORCE_ANIMATIONS=1 QT_LOGGING_RULES='*.debug=false'
# SCREEN is the virtual screen. Under Wayland, KWin draws in a window that
# fills it, so the same tools can take pictures and click.
export SCREEN=:8 DISPLAY=:8 RES
[ "$TYPE" = wayland ] && export DISPLAY=:7 WAYLAND_DISPLAY=wayland-0 QT_QPA_PLATFORM=wayland
# startplasma does this: applying a global theme writes its settings there
export XDG_CONFIG_DIRS=$HOME/.config/kdedefaults:/etc/xdg
D=$HOME/.local/share
mkdir -p $XDG_RUNTIME_DIR $D/icons $D/fonts $HOME/{Desktop,Documents,Downloads,Music,Pictures,Videos}
chmod 700 $XDG_RUNTIME_DIR

tar -xJf /w/dl/bib.tar.xz -C $D/icons; cp /w/dl/DMSans.ttf $D/fonts/; fc-cache -f $D/fonts
cp -R /w/dl/ws /tmp/ws; (cd /tmp/ws && ./install.sh -d $D/icons >/dev/null 2>&1)
echo hello > $HOME/Documents/notes.txt; echo x > $HOME/Desktop/todo.txt
cp /repo/docs/preview.png $HOME/Pictures/shot.png

# at 125 %, KWin's window has 1.25 times as many pixels as RES says
SCALE=${SCALE:-1}
pixels() { awk -v n="$1" -v s="$SCALE" 'BEGIN { print int(n * s) }'; }
Xvfb $SCREEN -screen 0 "$(pixels "${RES%x*}")x$(pixels "${RES#*x}")x24" +extension GLX +extension Composite >/tmp/x.log 2>&1 & sleep 1.5
# no automatic lock in the middle of the pictures
kwriteconfig6 --file kscreenlockerrc --group Daemon --key Autolock false
export -p > /tmp/env.sh
eval "$(dbus-launch --sh-syntax)"; echo "export DBUS_SESSION_BUS_ADDRESS='$DBUS_SESSION_BUS_ADDRESS'" > /tmp/bus.sh
dbus-update-activation-environment --all 2>/dev/null

# simulated Wi-Fi, Bluetooth, battery, sound, brightness and phone
if [ -n "${HARDWARE:-}" ]; then
  python3 /testenv/hardware.py >/tmp/hardware.err 2>&1 &
  for _ in $(seq 20); do grep -qs ready /tmp/hardware.log && break; sleep 1; done
fi

start_kwin() {
  if [ "$TYPE" = wayland ]; then
    kwin_wayland --scale "$SCALE" --x11-display $SCREEN --width ${RES%x*} --height ${RES#*x} --socket wayland-0 --xwayland --xwayland-display :7 >/tmp/kwin.log 2>&1 &
  else
    kwin_x11 --replace >/tmp/kwin.log 2>&1 &
  fi
  sleep 3
  if [ "$SCALE" != 1 ]; then kscreen-doctor "output.1.scale.$SCALE"; fi
}
start_shell() { plasmashell >/tmp/plasmashell.log 2>&1 & sleep 7; }

[ "$TYPE" = x11 ] && { "$(ls /usr/lib/*/libexec/kglobalacceld)" & }
kbuildsycoca6 >/dev/null 2>&1
start_kwin; start_shell
/repo/install.sh --no-packages --no-sddm "$@" >/tmp/install.log 2>&1; echo "install rc $?" >> /tmp/install.log

# log out and back in
/testenv/relogin.sh
touch /tmp/ready; wait

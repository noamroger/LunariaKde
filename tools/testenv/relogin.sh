#!/bin/bash
# In the container: restarts Plasma and KWin as a new login does.
pkill -x plasmashell; pkill -x krunner; sleep 1
# shellcheck disable=SC1090
for f in ~/.config/plasma-workspace/env/*.sh; do [ -f "$f" ] && . "$f"; done
if [ "$XDG_SESSION_TYPE" = wayland ]; then
  # KWin keeps running (the apps would lose their display): reload it
  qdbus6 org.kde.KWin /KWin reconfigure
else
  killall -q kwin_x11; sleep 1; (setsid kwin_x11 --replace >/tmp/kwin.log 2>&1 &); sleep 3
fi
(setsid plasmashell >/tmp/plasmashell.log 2>&1 &); sleep 7

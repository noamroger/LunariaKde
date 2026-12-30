#!/bin/bash
# In the container: cycle.sh REPO N, over a fresh shell each time. "panels" are
# the bars Plasma knows, "shown" those with a window: a black desktop has
# panels=1 shown=0 and a wallpaper of one colour.
dark=(); [ "$(kreadconfig6 --file kdeglobals --group General --key ColorScheme)" = LunariaDark ] && dark=(--dark)
bad=0
for i in $(seq "$2"); do
  pkill -x plasmashell; sleep 1.5; (setsid plasmashell >/tmp/plasmashell.log 2>&1 &); sleep 6
  "$1/install.sh" --no-packages --no-sddm --no-icons "${dark[@]}" >/tmp/cycle.log 2>&1; rc=$?
  sleep 5; /testenv/grab.sh /tmp/cycle.png
  # a bar covers the bottom of the wallpaper: colours in the middle and in the bar
  middle=$(convert /tmp/cycle.png -gravity center -crop 60%x40%+0+0 +repage -format %k info:)
  bar=$(convert /tmp/cycle.png -gravity south -crop 100%x5%+0+0 +repage -format %k info:)
  state=ok; { [ $rc = 0 ] && [ "$middle" -gt 50 ] && [ "$bar" -gt 300 ]; } || { state=BAD; bad=$((bad + 1)); }
  echo "$i $state rc=$rc colours: middle=$middle bar=$bar"
done
echo "$bad bad of $2"; [ $bad = 0 ]

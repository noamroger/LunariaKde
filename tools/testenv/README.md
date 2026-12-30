# Test session

Runs Lunaria in a real Plasma 6.6 session inside Docker (Ubuntu 26.04), under
X11 or Wayland, without a screen. Needs Docker, git, curl, and Python with
Pillow for `compare.py`.

```bash
cd tools/testenv
./testenv.sh build                        # once, about 5 minutes
./testenv.sh start new                    # light, X11, this checkout
./testenv.sh start newdark --dark --wayland
./testenv.sh shot new after               # pictures in $WORK/out/after-*.png
```

`start NAME --hardware` adds simulated hardware (`hardware.py`): Wi-Fi networks,
Bluetooth devices, a battery, power profiles, two screens with a brightness,
sound outputs, a microphone and a phone (KDE Connect). Every action that reaches
the brightness, power profile or phone services is written to
`/tmp/hardware.log` in the container; NetworkManager and BlueZ calls are in
`/tmp/mock-networkmanager.log` and `/tmp/mock-bluez5.log`. It proves that a
button calls the right service, not that a real device obeys.

`start NAME --lang fr` runs the session in French (or de, es, it, pt), KDE's own
texts included.

`start NAME --scale 1.25` runs a Wayland session at that scale. The positions in
`shots.sh` are for 100 %: click by hand at other scales.

Behind a proxy with its own certificate: `CA_BUNDLE=/path/ca.crt ./testenv.sh build`.

Before and after:

```bash
git worktree add /tmp/before origin/dev
./testenv.sh start old --repo /tmp/before
./testenv.sh shot old before
./compare.py $WORK/out/before $WORK/out/after
./testenv.sh snapshot old old.txt; ./testenv.sh snapshot new new.txt; diff old.txt new.txt
```

Upgrade: start a container on the old checkout, then
`./testenv.sh cycle old --repo "$PWD/../.." 5`, which also catches a black desktop.
Light/dark: `./testenv.sh switch new` applies the other version and comes back,
as System Settings does, and checks that every setting followed.
`./testenv.sh run NAME COMMAND` runs anything in the session.

Notifications: `./testenv.sh run new /testenv/notifications.sh` sends some,
restarts Plasma in between, and checks that each one shows once (30 seconds).

Containers have no network, so several can run side by side, but captures are
only reliable with two or three at a time on four cores.

Limits: under Wayland, KWin has no graphics card and draws without effects
(no blur, no window animation): check those under X11. No NetworkManager, sound card or battery without `--hardware`; even with it,
real devices need a real PC.
The clock, the blinking cursor and the blur make small differences.
KWin leaves its scripted effects off without a graphics card; start it with
`KWIN_EFFECTS_FORCE_ANIMATIONS=1` to see them.

Alt+Tab with `xdotool`: leave about 80 ms between the two keys (`keydown alt`,
`keydown Tab`, `keyup Tab`). Pressed at once, KWin often switches the window
without showing any switcher, KDE's own included.

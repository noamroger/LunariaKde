#!/usr/bin/env bash
# Runs Lunaria in a real Plasma session inside Docker, without a screen.
#
#   testenv.sh build                               image "lunaria-plasma" (about 5 min, once)
#   testenv.sh start NAME [--wayland] [--dark] [--repo DIR] [--size 1600x900] [--hardware] [--lang fr] [--scale 1.25] [-- install.sh options]
#   testenv.sh shot NAME PREFIX [shell|apps|gtk|session|all]   pictures in $WORK/out
#   testenv.sh cycle NAME [--repo DIR] [N]         reinstalls N times, checks bar and wallpaper
#   testenv.sh switch NAME                         light/dark switch and back, checks the settings
#   testenv.sh snapshot NAME FILE                  installed files and settings, one line each
#   testenv.sh run NAME COMMAND...                 a command in the session
#   testenv.sh stop NAME
#
# start installs the theme, then restarts the session as a new login would.
# $WORK (default: ~/.cache/lunaria-testenv) holds downloads and pictures.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
WORK="${WORK:-$HOME/.cache/lunaria-testenv}"
IMAGE="${IMAGE:-lunaria-plasma}"

cmd="${1:-help}"; [ $# -eq 0 ] || shift
session() { local c="$1"; shift; docker exec -u lun "$c" /testenv/in-session.sh "$@"; }

downloads() { # the packs install.sh would fetch: the containers have no network
  mkdir -p "$WORK/dl" "$WORK/out"; chmod 777 "$WORK/out"
  [ -d "$WORK/dl/ws" ] || git clone -q --depth 1 https://github.com/vinceliuice/WhiteSur-icon-theme.git "$WORK/dl/ws"
  [ -f "$WORK/dl/bib.tar.xz" ] || curl -fsSL -o "$WORK/dl/bib.tar.xz" https://github.com/ful1e5/Bibata_Cursor/releases/latest/download/Bibata-Modern-Ice.tar.xz
  [ -f "$WORK/dl/DMSans.ttf" ] || curl -fsSL -o "$WORK/dl/DMSans.ttf" "https://raw.githubusercontent.com/google/fonts/main/ofl/dmsans/DMSans%5Bopsz,wght%5D.ttf"
}

case "$cmd" in
  build)
    tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
    cp "$HERE/Dockerfile" "$tmp/"
    cat "${CA_BUNDLE:-/dev/null}" > "$tmp/ca.crt"
    docker build --network host --build-arg P="${HTTPS_PROXY:-}" -t "$IMAGE" "$tmp"
    ;;
  start)
    name="$1"; shift; repo="$ROOT"; type=x11; size=1600x900; hardware=; lang=; scale=1; args=()
    while [ $# -gt 0 ]; do
      case "$1" in
        --wayland) type=wayland ;;
        --dark) args+=(--dark) ;;
        --repo) repo="$(cd "$2" && pwd)"; shift ;;
        --size) size="$2"; shift ;;
        --hardware) hardware=1 ;;
        --lang) lang="$2"; shift ;;
        --scale) scale="$2"; type=wayland; shift ;;
        --) shift; args+=("$@"); break ;;
        *) echo "Unknown option: $1" >&2; exit 1 ;;
      esac
      shift
    done
    downloads
    docker rm -f "$name" >/dev/null 2>&1 || true
    docker run -d --init --name "$name" --network none --shm-size 1g --cap-add SYS_NICE \
      -v "$WORK:/w" -v "$HERE:/testenv:ro" -v "$repo:/repo:ro" "$IMAGE" sleep infinity >/dev/null
    # the obex service restarts forever without bluetooth
    docker exec "$name" bash -c 'useradd -m -s /bin/bash lun; mkdir -p /run/dbus /tmp/.X11-unix; chmod 1777 /tmp/.X11-unix; dbus-daemon --system --fork
      rm -f /usr/share/dbus-1/services/org.bluez.obex.service'
    docker exec -d -u lun -e RES="$size" -e TYPE="$type" -e HARDWARE="$hardware" -e LANGUAGE="$lang" -e SCALE="$scale" "$name" /testenv/session.sh "${args[@]}"
    for _ in $(seq 180); do docker exec "$name" test -f /tmp/ready && break; sleep 1; done
    docker exec "$name" cat /tmp/install.log
    docker exec "$name" grep -qx 'install rc 0' /tmp/install.log
    ;;
  shot) name="$1"; prefix="$2"; docker exec -u lun -e PFX="$prefix" "$name" /testenv/in-session.sh /testenv/shots.sh "${3:-all}" ;;
  cycle)
    name="$1"; shift; repo=/repo; n=5
    if [ "${1:-}" = --repo ]; then repo="$2"; shift 2; fi
    n="${1:-$n}"
    if [ "$repo" != /repo ]; then docker exec "$name" rm -rf /tmp/repo; docker cp -q "$repo" "$name:/tmp/repo"; repo=/tmp/repo; fi
    session "$name" /testenv/cycle.sh "$repo" "$n"
    ;;
  switch) session "$1" /testenv/switch.sh ;;
  snapshot) session "$1" /testenv/snapshot.sh > "$2"; wc -l "$2" ;;
  run) name="$1"; shift; session "$name" "$@" ;;
  stop) docker rm -f "$1" >/dev/null ;;
  *) sed -n '2,16p' "$0" ;;
esac

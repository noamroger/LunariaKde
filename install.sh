#!/usr/bin/env bash
# Installs the Lunaria theme for KDE Plasma 6 (current user).
#
#   ./install.sh                 light version (as in the LunariaOS videos)
#   ./install.sh --dark          dark version
#
# Run again, it updates Lunaria and keeps your version, your options and what
# you chose in Lunaria Settings (--defaults forgets them).
#
#   ./install.sh --help          every option
#
# Your current settings are backed up to ~/.config/lunaria-backup-<date>/
# and ./uninstall.sh restores them.
#
# This file only runs the steps. What each part of the theme installs is in
# install.d/NN-name.sh (see install.d/README.md).
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=install.d/lib.sh
. "$HERE/install.d/lib.sh"

VARIANT=""      # empty: the version in use, light the first time
PACKAGES=1
DOWNLOAD=1
KEEP=1           # 0 with --defaults
VARIANT_KEPT=0   # 1 when neither --light nor --dark was asked for
add_flag --light VARIANT light "light version (default the first time)"
add_flag --dark VARIANT dark "dark version"
add_flag --no-packages PACKAGES 0 "do not use the package manager (no sudo)"
add_flag --no-download DOWNLOAD 0 "download nothing (icons, cursor, font, widget)"
add_flag --defaults KEEP 0 "forget the choices kept from the last installation"
packages apt git curl fontconfig
packages dnf git curl fontconfig
packages pacman git curl fontconfig
packages zypper git curl fontconfig
config_files kdeglobals kwinrc plasmarc
load_modules
for arg in "$@"; do
  if [ "$arg" = --defaults ]; then KEEP=0; fi
done
if [ "$KEEP" = 1 ] && have kreadconfig6; then
  recall_options
  run_hook recall
fi

while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) sed -n '2,13p' "$0"; echo; print_options; exit 0 ;;
  esac
  parse_option "$@" || { echo "Unknown option: $1" >&2; exit 1; }
  shift "$OPTION_SHIFT"
done

if ! have kwriteconfig6 || ! have plasma-apply-lookandfeel; then
  echo "KDE Plasma 6 is required (kwriteconfig6 / plasma-apply-lookandfeel not found)." >&2
  echo "On Debian 13: sudo apt install kde-plasma-desktop" >&2
  exit 1
fi
if [ -z "$VARIANT" ]; then
  VARIANT=light
  VARIANT_KEPT="$KEEP"
  if [ "$KEEP" = 1 ] && [ "$(kread --file kdeglobals --group KDE --key LookAndFeelPackage)" = org.lunaria.desktop.dark ]; then VARIANT=dark; fi
fi
if [ "$KEEP" = 0 ]; then rm -f "$CONF/$LUNARIA_RC" "$CONF/lunaria-motion" "$CONF/lunaria-clock-style"; fi
save_options
KEPT="$(kept_options)"
if [ -n "$KEPT" ]; then say "Options: $KEPT (kept for the next updates)"; fi
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT

# ------------------------------------------------------------ packages
# Each package is installed on its own so one missing name does not block the rest.
has_package() { # has_package <package manager> <name>
  case "$1" in
    apt)    [ "$(dpkg-query -W -f '${db:Status-Status}' "$2" 2>/dev/null)" = installed ] ;;
    pacman) pacman -Q "$2" >/dev/null 2>&1 ;;
    *)      rpm -q "$2" >/dev/null 2>&1 ;;
  esac
}
install_packages() { # install_packages <package manager>
  local p missing=()
  for p in ${PKGS[$1]}; do
    has_package "$1" "$p" || missing+=("$p")
  done
  # nothing to install: no password asked
  if [ ${#missing[@]} -eq 0 ]; then return 0; fi
  if [ "$1" = apt ]; then sudo apt-get update -qq || true; fi
  for p in "${missing[@]}"; do
    case "$1" in
      apt)    sudo apt-get install -y -qq "$p" >/dev/null 2>&1 ;;
      dnf)    sudo dnf install -y -q "$p" >/dev/null 2>&1 ;;
      pacman) sudo pacman -S --needed --noconfirm "$p" >/dev/null 2>&1 ;;
      zypper) sudo zypper -q install -y "$p" >/dev/null 2>&1 ;;
    esac || warn "Package not installed: $p"
  done
}
if [ "$PACKAGES" = 1 ]; then
  say "Checking packages (window decoration engine, Kvantum, fonts…)…"
  if have apt-get; then install_packages apt
  elif have dnf; then install_packages dnf
  elif have pacman; then install_packages pacman
  elif have zypper; then install_packages zypper
  else
    warn "Unknown package manager: install git, curl, Aurorae, Kvantum, Inter and JetBrains Mono yourself."
  fi
fi

run_hook fetch

# ------------------------------------------------------------ backup
BACKUP="$CONF/lunaria-backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP"
for f in "${CONFIG_FILES[@]}"; do
  if [ -e "$CONF/$f" ]; then
    mkdir -p "$(dirname "$BACKUP/$f")"
    cp -a "$CONF/$f" "$BACKUP/$f"
  fi
done
UPGRADE=0   # 1 when installing over Lunaria
[ -f "$CONF/lunaria-last-backup" ] && UPGRADE=1
echo "$BACKUP" > "$CONF/lunaria-last-backup"
say "Current settings backed up to $BACKUP"

# ------------------------------------------------------------ install
RESTART_SHELL=0   # set to 1 by a module whose files Plasma only reads at startup
say "Copying theme files…"
# get.sh puts the previous version back when this file is still there at the end
touch "$HERE/.installing" 2>/dev/null || true
run_hook files
run_hook apply
run_hook finish
rm -f "$HERE/.installing"

if [ -n "$QDBUS" ]; then "$QDBUS" org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true; fi

say "Done! Log out and back in to apply everything."
say "Icons: $ICONS · Cursor: $CURSOR · Font: $UI_FONT · Loading screen: $LNF"
say "To undo: $HERE/uninstall.sh"

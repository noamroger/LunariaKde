#!/usr/bin/env bash
# Installs the Lunaria theme for KDE Plasma 6 (current user).
#
#   ./install.sh                 light version (as in the LunariaOS videos)
#   ./install.sh --dark          dark version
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

VARIANT=light
PACKAGES=1
DOWNLOAD=1
add_flag --light VARIANT light "light version (default)"
add_flag --dark VARIANT dark "dark version"
add_flag --no-packages PACKAGES 0 "do not use the package manager (no sudo)"
add_flag --no-download DOWNLOAD 0 "download nothing (icons, cursor, font, widget)"
packages apt git curl fontconfig
packages dnf git curl fontconfig
packages pacman git curl fontconfig
packages zypper git curl fontconfig
config_files kdeglobals kwinrc plasmarc
load_modules

while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) sed -n '2,9p' "$0"; echo; print_options; exit 0 ;;
  esac
  parse_option "$@" || { echo "Unknown option: $1" >&2; exit 1; }
  shift "$OPTION_SHIFT"
done

if ! have kwriteconfig6 || ! have plasma-apply-lookandfeel; then
  echo "KDE Plasma 6 is required (kwriteconfig6 / plasma-apply-lookandfeel not found)." >&2
  echo "On Debian 13: sudo apt install kde-plasma-desktop" >&2
  exit 1
fi
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT

# ------------------------------------------------------------ packages
# Each package is installed on its own so one missing name does not block the rest.
install_packages() { # install_packages <package manager>
  local p
  # shellcheck disable=SC2086
  for p in ${PKGS[$1]}; do
    case "$1" in
      apt)    sudo apt-get install -y -qq "$p" >/dev/null 2>&1 ;;
      dnf)    sudo dnf install -y -q "$p" >/dev/null 2>&1 ;;
      pacman) sudo pacman -S --needed --noconfirm "$p" >/dev/null 2>&1 ;;
      zypper) sudo zypper -q install -y "$p" >/dev/null 2>&1 ;;
    esac || warn "Package not installed: $p"
  done
}
if [ "$PACKAGES" = 1 ]; then
  say "Installing packages (window decoration engine, Kvantum, fonts, fallback icons)…"
  if have apt-get; then
    sudo apt-get update -qq || true
    install_packages apt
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
run_hook files
run_hook apply
run_hook finish

if [ -n "$QDBUS" ]; then "$QDBUS" org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true; fi

say "Done! Log out and back in to apply everything."
say "Icons: $ICONS · Cursor: $CURSOR · Font: $UI_FONT · Loading screen: $LNF"
say "To undo: $HERE/uninstall.sh"

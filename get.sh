#!/usr/bin/env bash
# Installation en une ligne de Lunaria pour KDE Plasma 6.
#
#   curl -fsSL https://raw.githubusercontent.com/noamroger/LunariaKde/main/get.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/noamroger/LunariaKde/main/get.sh | bash -s -- --dark
#
# Télécharge la dernière release, installe les dépendances selon la distribution
# (Debian/Ubuntu, Fedora, Arch, openSUSE) puis lance install.sh.
# Options : toutes celles de install.sh (--dark, --no-packages, --keep-layout…)
#           plus --version vX.Y.Z pour installer une release précise.
set -euo pipefail

REPO="noamroger/LunariaKde"
VERSION="latest"
ARGS=()
while [ $# -gt 0 ]; do
  case "$1" in
    --version) VERSION="${2:?--version attend un numéro, ex. v1.0.0}"; shift 2 ;;
    *) ARGS+=("$1"); shift ;;
  esac
done

say()  { printf '\033[1;34m◐\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m✗\033[0m %s\n' "$*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }

[ "$(id -u)" -ne 0 ] || die "Lance ce script avec ton utilisateur normal, pas en root (sudo sera demandé si besoin)."

# ------------------------------------------------------------ distribution
DISTRO=unknown
if [ -r /etc/os-release ]; then
  # shellcheck disable=SC1091
  . /etc/os-release
  case " ${ID:-} ${ID_LIKE:-} " in
    *" debian "*|*" ubuntu "*) DISTRO=debian ;;
    *" fedora "*|*" rhel "*)   DISTRO=fedora ;;
    *" arch "*)                DISTRO=arch ;;
    *" suse "*|*" opensuse "*) DISTRO=suse ;;
  esac
fi
say "Distribution détectée : ${PRETTY_NAME:-inconnue} ($DISTRO)"

need=()
for c in curl tar git fc-list; do have "$c" || need+=("$c"); done
if [ ${#need[@]} -gt 0 ]; then
  say "Outils manquants : ${need[*]}, installation…"
  case "$DISTRO" in
    debian) sudo apt-get update -qq && sudo apt-get install -y curl tar git fontconfig ;;
    fedora) sudo dnf install -y curl tar git fontconfig ;;
    arch)   sudo pacman -S --needed --noconfirm curl tar git fontconfig ;;
    suse)   sudo zypper install -y curl tar git fontconfig ;;
    *) die "Installe à la main : ${need[*]}" ;;
  esac
fi

if ! have plasmashell || ! have kwriteconfig6; then
  case "$DISTRO" in
    debian) hint="sudo apt install kde-plasma-desktop" ;;
    fedora) hint="sudo dnf install @kde-desktop-environment" ;;
    arch)   hint="sudo pacman -S plasma-meta" ;;
    suse)   hint="sudo zypper install -t pattern kde_plasma" ;;
    *)      hint="installe KDE Plasma 6 avec ton gestionnaire de paquets" ;;
  esac
  die "KDE Plasma 6 n'est pas installé. Installe-le d'abord ($hint), connecte-toi à une session Plasma, puis relance cette commande."
fi

# ------------------------------------------------------------ téléchargement
if [ "$VERSION" = latest ]; then
  URL="https://github.com/$REPO/releases/latest/download/lunaria-kde.tar.gz"
else
  URL="https://github.com/$REPO/releases/download/$VERSION/lunaria-kde.tar.gz"
fi
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
say "Téléchargement de Lunaria ($VERSION)…"
curl -fL --progress-bar "$URL" -o "$TMP/lunaria-kde.tar.gz" || die "Téléchargement impossible : $URL"
tar -xzf "$TMP/lunaria-kde.tar.gz" -C "$TMP"
[ -x "$TMP/lunaria-kde/install.sh" ] || die "Archive inattendue : install.sh introuvable."

# Garde une copie locale pour pouvoir désinstaller plus tard
DEST="${XDG_DATA_HOME:-$HOME/.local/share}/lunaria-kde"
rm -rf "$DEST"; cp -r "$TMP/lunaria-kde" "$DEST"

say "Lancement de l'installation…"
"$DEST/install.sh" ${ARGS[@]+"${ARGS[@]}"}
say "Pour désinstaller plus tard : $DEST/uninstall.sh"

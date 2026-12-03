#!/usr/bin/env bash
# Lunaria pour KDE Plasma 6 : installation / désinstallation en une ligne.
#
#   curl -fsSL https://raw.githubusercontent.com/noamroger/LunariaKde/main/get.sh | bash
#
# Sans option, un menu s'ouvre : installer (clair ou sombre), désinstaller, quitter.
# Pour sauter le menu :
#   ... | bash -s -- --install [--dark] [--no-packages] [--keep-layout] [--version vX.Y.Z]
#   ... | bash -s -- --uninstall
set -euo pipefail

REPO="noamroger/LunariaKde"
VERSION="latest"
ACTION=""
ARGS=()
while [ $# -gt 0 ]; do
  case "$1" in
    --install) ACTION=install; shift ;;
    --uninstall) ACTION=uninstall; shift ;;
    --version) VERSION="${2:?--version attend un numéro, ex. v1.0.0}"; shift 2 ;;
    *) ARGS+=("$1"); [ -n "$ACTION" ] || ACTION=install; shift ;;
  esac
done

say()  { printf '\033[1;34m◐\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m✗\033[0m %s\n' "$*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }

[ "$(id -u)" -ne 0 ] || die "Lance ce script avec ton utilisateur normal, pas en root (sudo sera demandé si besoin)."

DEST="${XDG_DATA_HOME:-$HOME/.local/share}/lunaria-kde"

# ------------------------------------------------------------ menu
# Avec « curl | bash », l'entrée standard est le script lui-même : on lit le
# clavier sur /dev/tty.
if [ -z "$ACTION" ]; then
  if [ -r /dev/tty ] && [ -w /dev/tty ]; then
    INSTALLED=""
    [ -x "$DEST/uninstall.sh" ] && INSTALLED=" (installé : v$(cat "$DEST/VERSION" 2>/dev/null || echo '?'))"
    {
      printf '\n\033[1m  ◐  Lunaria pour KDE Plasma 6\033[0m%s\n\n' "$INSTALLED"
      printf '  1) Installer (version claire)\n'
      printf '  2) Installer (version sombre)\n'
      printf '  3) Désinstaller\n'
      printf '  4) Quitter\n\n'
    } > /dev/tty
    while :; do
      printf '  Ton choix [1-4] : ' > /dev/tty
      read -r choice < /dev/tty || choice=4
      case "$choice" in
        1) ACTION=install; break ;;
        2) ACTION=install; ARGS+=(--dark); break ;;
        3) ACTION=uninstall; break ;;
        4|q|Q) say "Rien n'a été modifié."; exit 0 ;;
        *) printf '  Choix invalide.\n' > /dev/tty ;;
      esac
    done
  else
    ACTION=install
  fi
fi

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

download_release() {
  local url
  if [ "$VERSION" = latest ]; then
    url="https://github.com/$REPO/releases/latest/download/lunaria-kde.tar.gz"
  else
    url="https://github.com/$REPO/releases/download/$VERSION/lunaria-kde.tar.gz"
  fi
  say "Téléchargement de Lunaria ($VERSION)…"
  curl -fL --progress-bar "$url" -o "$TMP/lunaria-kde.tar.gz" || die "Téléchargement impossible : $url"
  tar -xzf "$TMP/lunaria-kde.tar.gz" -C "$TMP"
  [ -x "$TMP/lunaria-kde/install.sh" ] || die "Archive inattendue : install.sh introuvable."
}

TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT

# ------------------------------------------------------------ désinstallation
if [ "$ACTION" = uninstall ]; then
  if [ -x "$DEST/uninstall.sh" ]; then
    UNINSTALL="$DEST/uninstall.sh"
  else
    have curl && have tar || die "curl et tar sont nécessaires."
    download_release
    UNINSTALL="$TMP/lunaria-kde/uninstall.sh"
  fi
  say "Désinstallation de Lunaria…"
  "$UNINSTALL"
  rm -rf "$DEST"
  exit 0
fi

# ------------------------------------------------------------ installation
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

download_release

# Copie locale gardée pour pouvoir désinstaller plus tard (même hors ligne)
rm -rf "$DEST"; cp -r "$TMP/lunaria-kde" "$DEST"

say "Lancement de l'installation…"
"$DEST/install.sh" ${ARGS[@]+"${ARGS[@]}"}
say "Pour désinstaller plus tard, relance la même commande et choisis « Désinstaller »."

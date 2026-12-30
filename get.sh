#!/usr/bin/env bash
# Lunaria for KDE Plasma 6: one-line install / uninstall.
#
#   curl -fsSL https://raw.githubusercontent.com/noamroger/LunariaKde/main/get.sh | bash
#
# Without options a menu opens: install (light or dark), uninstall, quit.
# Skip the menu with options after "bash -s --":
#   ... | bash -s -- --install          an update keeps your version and your choices
#   ... | bash -s -- --install [--dark] [--logo crescent] [--no-packages] [--keep-layout]
#   ... | bash -s -- --uninstall
# Choose what to install:
#   (default)          latest release, built from the main branch
#   --version vX.Y.Z   a specific release
#   --dev              the current state of the dev branch (may be unstable)
set -euo pipefail

REPO="noamroger/LunariaKde"
RELEASE_TAG="latest"
CHANNEL="release"
ACTION=""
ARGS=()
while [ $# -gt 0 ]; do
  case "$1" in
    --install) ACTION=install; shift ;;
    --uninstall) ACTION=uninstall; shift ;;
    --dev) CHANNEL="dev"; shift ;;
    --version) RELEASE_TAG="${2:?--version needs a release tag, e.g. v1.2.0}"; shift 2 ;;
    *) ARGS+=("$1"); [ -n "$ACTION" ] || ACTION=install; shift ;;
  esac
done

say()  { printf '\033[1;34m◐\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m✗\033[0m %s\n' "$*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }

[ "$(id -u)" -ne 0 ] || die "Run this as your normal user, not as root (sudo is asked for when needed)."

DEST="${XDG_DATA_HOME:-$HOME/.local/share}/lunaria-kde"
SOURCE_LABEL="latest release"
case "$RELEASE_TAG" in
  latest|v[0-9]*.[0-9]*.[0-9]*) ;;
  [0-9]*.[0-9]*.[0-9]*) RELEASE_TAG="v$RELEASE_TAG" ;;
  *) die "Invalid --version \"$RELEASE_TAG\": expected a release tag such as v1.8.1." ;;
esac
case "$RELEASE_TAG" in *[!A-Za-z0-9._-]*) die "Invalid --version \"$RELEASE_TAG\"." ;; esac
[ "$RELEASE_TAG" != latest ] && SOURCE_LABEL="release $RELEASE_TAG"
[ "$CHANNEL" = dev ] && SOURCE_LABEL="dev branch"

# ------------------------------------------------------------ menu
# With "curl | bash" standard input is the script itself, so the keyboard is
# read from /dev/tty.
if [ -z "$ACTION" ]; then
  if [ -r /dev/tty ] && [ -w /dev/tty ]; then
    INSTALLED=""
    [ -x "$DEST/uninstall.sh" ] && INSTALLED=" (installed: $(cat "$DEST/VERSION" 2>/dev/null || echo '?'))"
    {
      printf '\n\033[1m  ◐  Lunaria for KDE Plasma 6\033[0m%s\n' "$INSTALLED"
      printf '     Source: %s\n\n' "$SOURCE_LABEL"
      if [ -n "$INSTALLED" ]; then
        printf '  u) Update, with all your settings\n'
      fi
      printf '  1) Install (light)\n'
      printf '  2) Install (dark)\n'
      printf '  3) Uninstall\n'
      printf '  4) Quit\n\n'
    } > /dev/tty
    while :; do
      printf '  Your choice: ' > /dev/tty
      read -r choice < /dev/tty || choice=4
      case "$choice" in
        u|U) [ -n "$INSTALLED" ] || continue; ACTION=install; break ;;
        1) ACTION=install; ARGS+=(--light); break ;;
        2) ACTION=install; ARGS+=(--dark); break ;;
        3) ACTION=uninstall; break ;;
        4|q|Q) say "Nothing was changed."; exit 0 ;;
        *) printf '  Invalid choice.\n' > /dev/tty ;;
      esac
    done
  else
    ACTION=install
  fi
fi

# ------------------------------------------------------------ distribution
DISTRO=unknown
DISTRO_NAME=unknown
# /etc/os-release is read in a subshell: sourcing it here would overwrite
# this script's variables with the distribution's own (NAME, VERSION, ID…).
if [ -r /etc/os-release ]; then
  # shellcheck disable=SC1091
  DISTRO_INFO="$(. /etc/os-release; printf '%s\n%s\n' "${PRETTY_NAME:-${NAME:-unknown}}" " ${ID:-} ${ID_LIKE:-} ")"
  DISTRO_NAME="${DISTRO_INFO%%$'\n'*}"
  case "${DISTRO_INFO#*$'\n'}" in
    *" debian "*|*" ubuntu "*) DISTRO=debian ;;
    *" fedora "*|*" rhel "*)   DISTRO=fedora ;;
    *" arch "*)                DISTRO=arch ;;
    *" suse "*|*" opensuse "*) DISTRO=suse ;;
  esac
fi

TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT

# download <url> <file>: one clean progress line. curl's own progress bar
# turns into a bouncing "#=O=-" animation when the server gives no size
# (GitHub branch archives, used by --dev), so the size is shown instead.
download() {
  local url="$1" out="$2" total=0 pid rc=0 size
  if [ ! -t 2 ]; then
    curl -fsSL "$url" -o "$out"
    return
  fi
  # the headers are saved as they arrive: the size comes from the last hop
  # (release files redirect to a storage server that refuses HEAD requests)
  curl -fsSL -D "$out.headers" "$url" -o "$out" &
  pid=$!
  while kill -0 "$pid" 2>/dev/null; do
    total="$(tr -d '\r' 2>/dev/null < "$out.headers" \
            | awk 'tolower($1) == "content-length:" { n = $2 } END { print n + 0 }')" || total=0
    size=0
    [ -f "$out" ] && size="$(wc -c < "$out")"
    if [ "${total:-0}" -gt 0 ]; then
      awk -v s="$size" -v t="$total" 'BEGIN { p = int(s * 100 / t); if (p > 100) p = 100
        bar = ""; for (i = 0; i < 30; i++) bar = bar (i < p * 30 / 100 ? "━" : "─")
        printf "\r  %s %3d %%  %.1f / %.1f MB ", bar, p, s / 1048576, t / 1048576 }' >&2
    else
      awk -v s="$size" 'BEGIN { printf "\r  %.1f MB downloaded ", s / 1048576 }' >&2
    fi
    sleep 0.2
  done
  wait "$pid" || rc=$?
  rm -f "$out.headers"
  printf '\r\033[K' >&2
  return "$rc"
}

# Downloads the theme into $TMP/lunaria-kde
fetch_theme() {
  local url
  if [ "$CHANNEL" = dev ]; then
    url="https://github.com/$REPO/archive/refs/heads/dev.tar.gz"
  elif [ "$RELEASE_TAG" = latest ]; then
    url="https://github.com/$REPO/releases/latest/download/lunaria-kde.tar.gz"
  else
    url="https://github.com/$REPO/releases/download/$RELEASE_TAG/lunaria-kde.tar.gz"
  fi
  say "Downloading Lunaria ($SOURCE_LABEL)…"
  download "$url" "$TMP/lunaria.tar.gz" || die "Download failed, nothing was changed. Check your connection, then try again. ($url)"
  mkdir -p "$TMP/extract"
  tar -xzf "$TMP/lunaria.tar.gz" -C "$TMP/extract" || die "The downloaded archive is damaged. Try again later."
  local dir
  dir="$(find "$TMP/extract" -mindepth 1 -maxdepth 1 -type d | head -1)"
  [ -n "$dir" ] && [ -x "$dir/install.sh" ] || die "Unexpected archive: install.sh not found."
  mv "$dir" "$TMP/lunaria-kde"
  if [ "$CHANNEL" = dev ]; then
    printf 'dev (%s)\n' "$(date +%Y-%m-%d)" > "$TMP/lunaria-kde/VERSION"
  fi
}

# ------------------------------------------------------------ uninstall
if [ "$ACTION" = uninstall ]; then
  if [ -x "$DEST/uninstall.sh" ]; then
    UNINSTALL="$DEST/uninstall.sh"
  else
    { have curl && have tar; } || die "curl and tar are required."
    fetch_theme
    UNINSTALL="$TMP/lunaria-kde/uninstall.sh"
  fi
  say "Uninstalling Lunaria…"
  "$UNINSTALL"
  rm -rf "$DEST"
  exit 0
fi

# ------------------------------------------------------------ install
say "Detected distribution: $DISTRO_NAME ($DISTRO)"

need=()
for c in curl tar git fc-list; do have "$c" || need+=("$c"); done
if [ ${#need[@]} -gt 0 ]; then
  say "Missing tools: ${need[*]}, installing…"
  case "$DISTRO" in
    debian) sudo apt-get update -qq && sudo apt-get install -y curl tar git fontconfig ;;
    fedora) sudo dnf install -y curl tar git fontconfig ;;
    arch)   sudo pacman -S --needed --noconfirm curl tar git fontconfig ;;
    suse)   sudo zypper install -y curl tar git fontconfig ;;
    *) die "Please install: ${need[*]}" ;;
  esac
fi

if ! have plasmashell || ! have kwriteconfig6; then
  case "$DISTRO" in
    debian) hint="sudo apt install kde-plasma-desktop" ;;
    fedora) hint="sudo dnf install @kde-desktop-environment" ;;
    arch)   hint="sudo pacman -S plasma-meta" ;;
    suse)   hint="sudo zypper install -t pattern kde_plasma" ;;
    *)      hint="install KDE Plasma 6 with your package manager" ;;
  esac
  die "KDE Plasma 6 is not installed. Install it first ($hint), log in to a Plasma session, then run this command again."
fi

fetch_theme

# Until the new version is installed, the previous one stays beside it: when the
# installation fails or is stopped, it comes back.
PREVIOUS="$DEST.previous"
CHOICES="${XDG_CONFIG_HOME:-$HOME/.config}/lunariarc"
bring_back() {
  local code=$? args=(--no-packages --no-download) theme
  set +e
  trap '' INT HUP TERM
  # the window can be closed already
  if ! printf '' 2>/dev/null >/dev/tty; then exec >/dev/null 2>&1; fi
  if [ -d "$PREVIOUS" ]; then
    printf '\033[1;31m✗\033[0m The installation did not finish.\n'
    local started=0
    if [ -e "$DEST/.installing" ]; then started=1; fi
    rm -rf "$DEST"; mv "$PREVIOUS" "$DEST"
    if [ -f "$TMP/choices" ]; then cp -f "$TMP/choices" "$CHOICES"; else rm -f "$CHOICES"; fi
    if [ "$started" = 1 ]; then
      say "Putting Lunaria $(cat "$DEST/VERSION" 2>/dev/null) back…"
      # versions that do not remember the choices
      if ! grep -q recall_options "$DEST/install.sh"; then
        theme="$(kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage)"
        case "$theme" in *.dark) args+=(--dark) ;; esac
      fi
      "$DEST/install.sh" "${args[@]}" >"$TMP/back.log" 2>&1 || { tail -5 "$TMP/back.log"; code=1; }
    fi
    say "Lunaria $(cat "$DEST/VERSION" 2>/dev/null) is still installed, with your settings."
  fi
  rm -rf "$TMP"
  exit "$code"
}
# stopped during the previous update, by a power cut for instance
if [ -d "$PREVIOUS" ]; then
  if [ -e "$DEST/.installing" ] || [ ! -x "$DEST/install.sh" ]; then rm -rf "$DEST"; mv "$PREVIOUS" "$DEST"; else rm -rf "$PREVIOUS"; fi
fi
if [ -f "$CHOICES" ]; then cp -f "$CHOICES" "$TMP/choices"; fi
trap bring_back EXIT
trap 'exit 130' INT; trap 'exit 129' HUP TERM

# Keep a local copy so it can be uninstalled later, even offline
mkdir -p "${DEST%/*}"
if [ -d "$DEST" ]; then mv "$DEST" "$PREVIOUS"; fi
cp -R "$TMP/lunaria-kde" "$DEST"

say "Starting the installation…"
"$DEST/install.sh" ${ARGS[@]+"${ARGS[@]}"}
rm -rf "$PREVIOUS"
say "To uninstall later, run the same command again and choose \"Uninstall\"."

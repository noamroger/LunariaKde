#!/usr/bin/env bash
# Installe le thème Lunaria pour KDE Plasma 6 (utilisateur courant).
#
#   ./install.sh                 version claire (comme les vidéos LunariaOS)
#   ./install.sh --dark          version sombre
#   ./install.sh --no-packages   ne touche pas au gestionnaire de paquets (pas de sudo)
#   ./install.sh --no-download   ne télécharge rien (icônes, curseur, police, widget)
#   ./install.sh --keep-layout   garde tes panneaux actuels
#
# Ta config actuelle est sauvegardée dans ~/.config/lunaria-backup-<date>/ ;
# ./uninstall.sh la restaure.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
CONF="${XDG_CONFIG_HOME:-$HOME/.config}"

VARIANT=light
PACKAGES=1
DOWNLOAD=1
RESET_LAYOUT=1
for arg in "$@"; do
  case "$arg" in
    --dark) VARIANT=dark ;;
    --light) VARIANT=light ;;
    --no-packages) PACKAGES=0 ;;
    --no-download) DOWNLOAD=0 ;;
    --keep-layout) RESET_LAYOUT=0 ;;
    -h|--help) sed -n '2,12p' "$0"; exit 0 ;;
    *) echo "Option inconnue : $arg" >&2; exit 1 ;;
  esac
done

say()  { printf '\033[1;34m◐\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!\033[0m %s\n' "$*" >&2; }
have() { command -v "$1" >/dev/null 2>&1; }
has_font() { fc-list : family 2>/dev/null | grep -i -- "$1" >/dev/null; }

# ------------------------------------------------------------ vérifications
if ! have kwriteconfig6 || ! have plasma-apply-lookandfeel; then
  echo "KDE Plasma 6 est requis (kwriteconfig6 / plasma-apply-lookandfeel introuvables)." >&2
  echo "Sur Debian 13 : sudo apt install kde-plasma-desktop" >&2
  exit 1
fi
QDBUS=""
for q in qdbus6 qdbus-qt6 qdbus; do have "$q" && { QDBUS="$q"; break; }; done
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT

# ------------------------------------------------------------ paquets
if [ "$PACKAGES" = 1 ]; then
  say "Paquets de base (git, curl, Inter, JetBrains Mono, Papirus en secours)…"
  if have apt-get; then
    sudo apt-get install -y git curl fonts-inter fonts-jetbrains-mono papirus-icon-theme || warn "Paquets non installés, on continue."
  elif have dnf; then
    sudo dnf install -y git curl rsms-inter-fonts jetbrains-mono-fonts papirus-icon-theme || warn "Paquets non installés, on continue."
  elif have pacman; then
    sudo pacman -S --needed --noconfirm git curl inter-font ttf-jetbrains-mono papirus-icon-theme || warn "Paquets non installés, on continue."
  elif have zypper; then
    sudo zypper install -y git curl google-inter-fonts jetbrains-mono-fonts papirus-icon-theme || warn "Paquets non installés, on continue."
  else
    warn "Gestionnaire de paquets inconnu : installe git, curl, Inter et JetBrains Mono à la main."
  fi
fi

# ------------------------------------------------------------ téléchargements
ICONS_LIGHT=Papirus-Light; ICONS_DARK=Papirus-Dark
CURSOR=breeze_cursors
UI_FONT=Inter
if [ "$DOWNLOAD" = 1 ] && have curl; then
  # Icônes WhiteSur : dossiers bleus, icônes brillantes en relief, très proches des vidéos
  if [ -d "$DATA/icons/WhiteSur" ]; then
    ICONS_LIGHT=WhiteSur; ICONS_DARK=WhiteSur-dark
  elif have git; then
    say "Icônes WhiteSur…"
    if git clone -q --depth 1 https://github.com/vinceliuice/WhiteSur-icon-theme.git "$TMP/whitesur" \
       && (cd "$TMP/whitesur" && ./install.sh -d "$DATA/icons" >/dev/null); then
      ICONS_LIGHT=WhiteSur; ICONS_DARK=WhiteSur-dark
    else
      warn "WhiteSur non installé : icônes Papirus utilisées."
    fi
  fi

  # Curseur Bibata Modern Ice : flèche blanche arrondie à contour noir
  if [ -d "$DATA/icons/Bibata-Modern-Ice" ]; then
    CURSOR=Bibata-Modern-Ice
  else
    say "Curseur Bibata Modern Ice…"
    if curl -fsSL https://github.com/ful1e5/Bibata_Cursor/releases/latest/download/Bibata-Modern-Ice.tar.xz -o "$TMP/bibata.tar.xz" \
       && tar -xJf "$TMP/bibata.tar.xz" -C "$DATA/icons"; then
      CURSOR=Bibata-Modern-Ice
    else
      warn "Curseur non téléchargé : Breeze utilisé."
    fi
  fi

  # Police DM Sans : la plus proche de celle des vidéos
  mkdir -p "$DATA/fonts"
  if has_font "DM Sans"; then
    UI_FONT="DM Sans"
  else
    say "Police DM Sans…"
    if curl -fsSL "https://github.com/google/fonts/raw/main/ofl/dmsans/DMSans%5Bopsz,wght%5D.ttf" -o "$DATA/fonts/DMSans.ttf" \
       && curl -fsSL "https://github.com/google/fonts/raw/main/ofl/dmsans/DMSans-Italic%5Bopsz,wght%5D.ttf" -o "$DATA/fonts/DMSans-Italic.ttf"; then
      fc-cache -f "$DATA/fonts" >/dev/null 2>&1 || true
      UI_FONT="DM Sans"
    else
      rm -f "$DATA/fonts/DMSans.ttf" "$DATA/fonts/DMSans-Italic.ttf"
      warn "DM Sans non téléchargée : Inter utilisée."
    fi
  fi

  # « Activity Bar » : widget Plasmusic Toolbar (pochette + titre en capsule)
  if have kpackagetool6; then
    if kpackagetool6 -t Plasma/Applet -s plasmusic-toolbar >/dev/null 2>&1; then
      :
    else
      say "Widget musique Plasmusic Toolbar…"
      URL="$(curl -fsSL https://api.github.com/repos/ccatterina/plasmusic-toolbar/releases/latest 2>/dev/null \
            | grep -o '"browser_download_url": *"[^"]*\.plasmoid"' | head -1 | cut -d'"' -f4 || true)"
      if [ -n "$URL" ] && curl -fsSL "$URL" -o "$TMP/plasmusic.plasmoid"; then
        kpackagetool6 -t Plasma/Applet -i "$TMP/plasmusic.plasmoid" >/dev/null || warn "Widget non installé : lecteur média standard utilisé."
      else
        warn "Widget introuvable : lecteur média standard de Plasma utilisé."
      fi
    fi
  fi
fi
has_font "$UI_FONT" || UI_FONT="Noto Sans"

# ------------------------------------------------------------ sauvegarde
BACKUP="$CONF/lunaria-backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP"
for f in kdeglobals kwinrc plasmarc kscreenlockerrc kcminputrc ksplashrc \
         plasma-org.kde.plasma.desktop-appletsrc plasmashellrc; do
  [ -f "$CONF/$f" ] && cp -a "$CONF/$f" "$BACKUP/"
done
echo "$BACKUP" > "$CONF/lunaria-last-backup"
say "Config actuelle sauvegardée dans $BACKUP"

# ------------------------------------------------------------ copie du thème
say "Copie des fichiers du thème…"
mkdir -p "$DATA/color-schemes" "$DATA/plasma/desktoptheme" "$DATA/plasma/look-and-feel" \
         "$DATA/aurorae/themes" "$DATA/wallpapers" "$DATA/icons/hicolor/scalable/apps"
cp -f "$HERE"/color-schemes/*.colors "$DATA/color-schemes/"
rm -rf "$DATA/plasma/desktoptheme/lunaria"
cp -r "$HERE/desktoptheme/lunaria" "$DATA/plasma/desktoptheme/"
for d in "$HERE"/look-and-feel/*/; do
  n="$(basename "$d")"; rm -rf "$DATA/plasma/look-and-feel/$n"; cp -r "$d" "$DATA/plasma/look-and-feel/$n"
done
for d in "$HERE"/aurorae/*/; do
  n="$(basename "$d")"; rm -rf "$DATA/aurorae/themes/$n"; cp -r "$d" "$DATA/aurorae/themes/$n"
done
for d in "$HERE"/wallpapers/*/; do
  n="$(basename "$d")"; rm -rf "$DATA/wallpapers/$n"; cp -r "$d" "$DATA/wallpapers/$n"
done
cp -f "$HERE/icons/lunaria-start.svg" "$DATA/icons/hicolor/scalable/apps/"

# ------------------------------------------------------------ thème global
if [ "$VARIANT" = dark ]; then
  LNF=org.lunaria.desktop.dark; SCHEME=LunariaDark; DECO=LunariaDark; ICONS=$ICONS_DARK
else
  LNF=org.lunaria.desktop; SCHEME=LunariaLight; DECO=Lunaria; ICONS=$ICONS_LIGHT
fi

say "Application du thème global ($LNF)…"
if [ "$RESET_LAYOUT" = 1 ]; then
  plasma-apply-lookandfeel -a "$LNF" --resetLayout
else
  plasma-apply-lookandfeel -a "$LNF"
fi
plasma-apply-colorscheme "$SCHEME" >/dev/null 2>&1 || true
plasma-apply-desktoptheme lunaria >/dev/null 2>&1 || true
have plasma-apply-cursortheme && plasma-apply-cursortheme "$CURSOR" >/dev/null 2>&1 || true
have plasma-apply-wallpaperimage && plasma-apply-wallpaperimage "$DATA/wallpapers/LunariaHalo" >/dev/null 2>&1 || true
k() { kwriteconfig6 "$@"; }
k --file kdeglobals --group Icons --key Theme "$ICONS"

# ------------------------------------------------------------ réglages fins
say "Police, fenêtres, effets et animations…"
f() { printf '%s,%s,-1,5,%s,0,0,0,0,0,0,0,0,0,0,1' "$1" "$2" "$3"; }
k --file kdeglobals --group General --key font                 "$(f "$UI_FONT" 10 400)"
k --file kdeglobals --group General --key menuFont             "$(f "$UI_FONT" 10 400)"
k --file kdeglobals --group General --key toolBarFont          "$(f "$UI_FONT" 10 400)"
k --file kdeglobals --group General --key smallestReadableFont "$(f "$UI_FONT" 8 400)"
k --file kdeglobals --group WM      --key activeFont           "$(f "$UI_FONT" 10 600)"
has_font "JetBrains Mono" && \
  k --file kdeglobals --group General --key fixed "$(f "JetBrains Mono" 10 400)"

# Fenêtres : boutons monochromes à droite (réduire, agrandir, fermer)
k --file kwinrc --group org.kde.kdecoration2 --key library org.kde.kwin.aurorae
k --file kwinrc --group org.kde.kdecoration2 --key theme "__aurorae__svg__$DECO"
k --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnLeft ""
k --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnRight "IAX"
k --file kwinrc --group org.kde.kdecoration2 --key BorderSize None
k --file kwinrc --group org.kde.kdecoration2 --key BorderSizeAuto false

# Effets : flou fort sous la barre et les popups, animations fluides
k --file kwinrc --group Plugins --key blurEnabled true
k --file kwinrc --group Plugins --key contrastEnabled true
k --file kwinrc --group Plugins --key scaleEnabled true
k --file kwinrc --group Plugins --key glideEnabled false
k --file kwinrc --group Plugins --key fadingpopupsEnabled true
k --file kwinrc --group Plugins --key magiclampEnabled true
k --file kwinrc --group Plugins --key squashEnabled false
k --file kwinrc --group Plugins --key slideEnabled true
k --file kwinrc --group Plugins --key overviewEnabled true
k --file kwinrc --group Effect-blur --key BlurStrength 13
k --file kwinrc --group Effect-blur --key NoiseStrength 2
k --file kdeglobals --group KDE --key AnimationDurationFactor 0.8

# « Multitâche en une touche » : appui seul sur Super = Vue d'ensemble
k --file kwinrc --group ModifierOnlyShortcuts --key Meta \
  "org.kde.kglobalaccel,/component/kwin,org.kde.kglobalaccel.Component,invokeShortcut,Overview"

# Écran de verrouillage avec le fond « Nuages »
k --file kscreenlockerrc --group Greeter --key WallpaperPlugin org.kde.image
k --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General \
  --key Image "file://$DATA/wallpapers/LunariaNuages"

# Plasma 6.5+ : bascule automatique clair/sombre entre les deux variantes
k --file kdeglobals --group KDE --key DefaultLightLookAndFeel org.lunaria.desktop
k --file kdeglobals --group KDE --key DefaultDarkLookAndFeel  org.lunaria.desktop.dark

# ------------------------------------------------------------ rechargement
[ -n "$QDBUS" ] && "$QDBUS" org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
have gtk-update-icon-cache && gtk-update-icon-cache -q "$DATA/icons/hicolor" 2>/dev/null || true

say "Terminé ! Déconnecte-toi puis reconnecte-toi pour que tout soit pris en compte."
say "Icônes : $ICONS · Curseur : $CURSOR · Police : $UI_FONT"
say "Pour revenir en arrière : $HERE/uninstall.sh"

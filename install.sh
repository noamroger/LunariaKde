#!/usr/bin/env bash
# Installs the Lunaria theme for KDE Plasma 6 (current user).
#
#   ./install.sh                 light version (as in the LunariaOS videos)
#   ./install.sh --dark          dark version
#   ./install.sh --no-packages   do not use the package manager (no sudo)
#   ./install.sh --no-download   download nothing (icons, cursor, font, widget)
#   ./install.sh --keep-layout   keep your current panels
#   ./install.sh --logo NAME     launcher logo: sparkle (default), orbit, crescent,
#                                halo, classic, or the path to your own .svg/.png
#   ./install.sh --no-sddm       keep your login screen (the Lunaria one needs sudo)
#   ./install.sh --no-icons      keep WhiteSur (or Papirus) icons, not the Lunaria icon set
#
# Your current settings are backed up to ~/.config/lunaria-backup-<date>/
# and ./uninstall.sh restores them.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
CONF="${XDG_CONFIG_HOME:-$HOME/.config}"

VARIANT=light
PACKAGES=1
DOWNLOAD=1
RESET_LAYOUT=1
LOGO=sparkle
SDDM=1
LUNARIA_ICONS=1
while [ $# -gt 0 ]; do
  arg="$1"; shift
  case "$arg" in
    --logo) LOGO="${1:?--logo needs a name (sparkle, orbit, crescent, halo, classic) or a file}"; shift ;;
    --logo=*) LOGO="${arg#--logo=}" ;;
    --dark) VARIANT=dark ;;
    --light) VARIANT=light ;;
    --no-packages) PACKAGES=0 ;;
    --no-download) DOWNLOAD=0 ;;
    --keep-layout) RESET_LAYOUT=0 ;;
    --no-sddm) SDDM=0 ;;
    --no-icons) LUNARIA_ICONS=0 ;;
    -h|--help) sed -n '2,16p' "$0"; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; exit 1 ;;
  esac
done

say()  { printf '\033[1;34m◐\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!\033[0m %s\n' "$*" >&2; }
have() { command -v "$1" >/dev/null 2>&1; }
has_lib() { find /usr/lib /usr/lib64 -path "*$1*" -print -quit 2>/dev/null | grep -q .; }
has_font() { fc-list : family 2>/dev/null | grep -i -- "$1" >/dev/null; }

# ------------------------------------------------------------ checks
if ! have kwriteconfig6 || ! have plasma-apply-lookandfeel; then
  echo "KDE Plasma 6 is required (kwriteconfig6 / plasma-apply-lookandfeel not found)." >&2
  echo "On Debian 13: sudo apt install kde-plasma-desktop" >&2
  exit 1
fi
QDBUS=""
for q in qdbus6 qdbus-qt6 qdbus; do have "$q" && { QDBUS="$q"; break; }; done
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT

# ------------------------------------------------------------ packages
# Each package is installed on its own so one missing name does not block the rest.
pkg_install() {
  local pm="$1"; shift
  for p in "$@"; do
    case "$pm" in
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
    pkg_install apt git curl fontconfig kwin-style-aurorae qt6-style-kvantum fonts-inter fonts-jetbrains-mono papirus-icon-theme
  elif have dnf; then
    pkg_install dnf git curl fontconfig aurorae kvantum rsms-inter-fonts jetbrains-mono-fonts papirus-icon-theme
  elif have pacman; then
    pkg_install pacman git curl fontconfig aurorae kvantum inter-font ttf-jetbrains-mono papirus-icon-theme
  elif have zypper; then
    pkg_install zypper git curl fontconfig aurorae kvantum-qt6 google-inter-fonts jetbrains-mono-fonts papirus-icon-theme
  else
    warn "Unknown package manager: install git, curl, Aurorae, Kvantum, Inter and JetBrains Mono yourself."
  fi
fi

# ------------------------------------------------------------ downloads
ICONS_LIGHT=Papirus-Light; ICONS_DARK=Papirus-Dark
CURSOR=breeze_cursors
UI_FONT=Inter
if [ "$DOWNLOAD" = 1 ] && have curl; then
  # WhiteSur icons: blue folders and glossy, rounded app icons, closest to the videos
  if [ -d "$DATA/icons/WhiteSur" ]; then
    ICONS_LIGHT=WhiteSur; ICONS_DARK=WhiteSur-dark
  elif have git; then
    say "WhiteSur icons…"
    if git clone -q --depth 1 https://github.com/vinceliuice/WhiteSur-icon-theme.git "$TMP/whitesur" \
       && (cd "$TMP/whitesur" && ./install.sh -d "$DATA/icons" >/dev/null); then
      ICONS_LIGHT=WhiteSur; ICONS_DARK=WhiteSur-dark
    else
      warn "WhiteSur not installed: using Papirus icons."
    fi
  fi

  # Bibata Modern Ice cursor: rounded white arrow with a black outline
  if [ -d "$DATA/icons/Bibata-Modern-Ice" ]; then
    CURSOR=Bibata-Modern-Ice
  else
    say "Bibata Modern Ice cursor…"
    if curl -fsSL https://github.com/ful1e5/Bibata_Cursor/releases/latest/download/Bibata-Modern-Ice.tar.xz -o "$TMP/bibata.tar.xz" \
       && mkdir -p "$DATA/icons" && tar -xJf "$TMP/bibata.tar.xz" -C "$DATA/icons"; then
      CURSOR=Bibata-Modern-Ice
    else
      warn "Cursor not downloaded: using Breeze."
    fi
  fi

  # DM Sans font: closest to the one in the videos
  mkdir -p "$DATA/fonts"
  if has_font "DM Sans"; then
    UI_FONT="DM Sans"
  else
    say "DM Sans font…"
    if curl -fsSL "https://raw.githubusercontent.com/google/fonts/main/ofl/dmsans/DMSans%5Bopsz,wght%5D.ttf" -o "$DATA/fonts/DMSans.ttf" \
       && curl -fsSL "https://raw.githubusercontent.com/google/fonts/main/ofl/dmsans/DMSans-Italic%5Bopsz,wght%5D.ttf" -o "$DATA/fonts/DMSans-Italic.ttf"; then
      fc-cache -f "$DATA/fonts" >/dev/null 2>&1 || true
      UI_FONT="DM Sans"
    else
      rm -f "$DATA/fonts/DMSans.ttf" "$DATA/fonts/DMSans-Italic.ttf"
      warn "DM Sans not downloaded: using Inter."
    fi
  fi

  # "Activity Bar": Plasmusic Toolbar widget (album art and title in a pill)
  if have kpackagetool6 && ! kpackagetool6 -t Plasma/Applet -s plasmusic-toolbar >/dev/null 2>&1; then
    say "Plasmusic Toolbar music widget…"
    URL="$(curl -fsSL https://api.github.com/repos/ccatterina/plasmusic-toolbar/releases/latest 2>/dev/null \
          | grep -o '"browser_download_url": *"[^"]*\.plasmoid"' | head -1 | cut -d'"' -f4 || true)"
    if [ -n "$URL" ] && curl -fsSL "$URL" -o "$TMP/plasmusic.plasmoid"; then
      kpackagetool6 -t Plasma/Applet -i "$TMP/plasmusic.plasmoid" >/dev/null || warn "Widget not installed: using Plasma's media player."
    else
      warn "Widget not found: using Plasma's media player."
    fi
  fi
fi
has_font "$UI_FONT" || UI_FONT="Noto Sans"
# some WhiteSur installs only have the light variant
[ "$ICONS_DARK" = WhiteSur-dark ] && [ ! -d "$DATA/icons/WhiteSur-dark" ] && ICONS_DARK=WhiteSur

# ------------------------------------------------------------ backup
BACKUP="$CONF/lunaria-backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP"
for f in kdeglobals kwinrc plasmarc kscreenlockerrc kcminputrc ksplashrc krunnerrc kglobalshortcutsrc konsolerc \
         plasma-org.kde.plasma.desktop-appletsrc plasmashellrc; do
  [ -f "$CONF/$f" ] && cp -a "$CONF/$f" "$BACKUP/"
done
[ -d "$CONF/Kvantum" ] && cp -a "$CONF/Kvantum" "$BACKUP/"

# Pinned taskbar apps survive a reinstall: uninstall.sh saves them to
# lunaria-launchers; when reinstalling over Lunaria, the current pins are used.
read_launchers() { # first non-empty "launchers=" of a task manager in the panel config
  awk -F= '/^\[/{sec=$0} /^launchers=/ && sec ~ /\[Configuration\]\[General\]/ && $2 != "" {sub(/^launchers=/, ""); print; exit}' \
    "$CONF/plasma-org.kde.plasma.desktop-appletsrc" 2>/dev/null
}
LAUNCHERS=""
if [ -s "$CONF/lunaria-launchers" ]; then
  LAUNCHERS="$(head -1 "$CONF/lunaria-launchers")"
elif [ -f "$CONF/lunaria-last-backup" ]; then
  LAUNCHERS="$(read_launchers || true)"
fi
echo "$BACKUP" > "$CONF/lunaria-last-backup"
say "Current settings backed up to $BACKUP"

# ------------------------------------------------------------ copy theme files
say "Copying theme files…"
mkdir -p "$DATA/color-schemes" "$DATA/plasma/desktoptheme" "$DATA/plasma/look-and-feel" \
         "$DATA/aurorae/themes" "$DATA/wallpapers" "$DATA/icons/hicolor/scalable/apps" "$CONF/Kvantum"
cp -f "$HERE"/color-schemes/*.colors "$DATA/color-schemes/"
rm -rf "$DATA/plasma/desktoptheme/lunaria"
cp -r "$HERE/desktoptheme/lunaria" "$DATA/plasma/desktoptheme/"
copy_dirs() { # copy_dirs <source dir> <destination dir>
  for d in "$1"/*/; do
    local n; n="$(basename "$d")"
    rm -rf "${2:?}/$n"; cp -r "$d" "$2/$n"
  done
}
copy_dirs "$HERE/look-and-feel" "$DATA/plasma/look-and-feel"
copy_dirs "$HERE/aurorae" "$DATA/aurorae/themes"
copy_dirs "$HERE/wallpapers" "$DATA/wallpapers"
copy_dirs "$HERE/kvantum" "$CONF/Kvantum"
mkdir -p "$DATA/plasma/plasmoids"
NEW_WIDGETS=0
for w in "$HERE"/plasmoids/*/; do [ -d "$DATA/plasma/plasmoids/$(basename "$w")" ] || NEW_WIDGETS=1; done
copy_dirs "$HERE/plasmoids" "$DATA/plasma/plasmoids"
# KWin effects: Plasma 6.6+ splits X11 and Wayland data folders, older versions use kwin/
for k in kwin kwin-wayland kwin-x11; do
  mkdir -p "$DATA/$k/effects"; copy_dirs "$HERE/kwin-effects" "$DATA/$k/effects"
done

# Lunaria icons: the same drawings for both variants. Each copy falls back to
# the icon pack that suits its colours (WhiteSur or Papirus, then Breeze) for
# the icons Lunaria does not draw (brand logos, toolbar and status icons).
install_icons() { # install_icons <folder> <display name> <fallbacks>
  local dest="$DATA/icons/$1"
  rm -rf "$dest"
  mkdir -p "$DATA/icons"
  cp -r "$HERE/icon-theme/Lunaria" "$dest"
  sed -i -e "s/^Name=.*/Name=$2/" -e "s/^Inherits=.*/Inherits=$3,hicolor/" "$dest/index.theme"
  # light symbols on the dark variant (KDE recolours them anyway, GTK does not)
  [ "$1" = Lunaria-Dark ] && find "$dest/status" -type f -name '*.svg' -exec sed -i 's/color:#232629/color:#F2F4F7/' {} +
  # status, action and other icons the fallback themes draw keep their own
  # look instead of a Lunaria drawing with a similar name (see the script)
  local -a fb
  IFS=, read -r -a fb <<< "$3,hicolor"
  "$HERE/icon-theme/link-fallbacks.sh" "$dest" "${fb[@]}" >/dev/null || warn "Icon fallbacks not linked for $1."
}
if [ "$LUNARIA_ICONS" = 1 ] && [ -f "$HERE/icon-theme/Lunaria/index.theme" ]; then
  install_icons Lunaria "Lunaria" "$ICONS_LIGHT,breeze"
  install_icons Lunaria-Dark "Lunaria Dark" "$ICONS_DARK,breeze-dark"
  ICONS_LIGHT=Lunaria; ICONS_DARK=Lunaria-Dark
fi

# Terminal: Lunaria profile (dark see-through glass, as in LunariaOS)
mkdir -p "$DATA/konsole"
cp -f "$HERE"/konsole/Lunaria.profile "$HERE"/konsole/Lunaria.colorscheme "$DATA/konsole/"

# Launcher logo: a built-in name or the user's own file
"$HERE/set-logo.sh" "$LOGO" --no-reload || warn "Logo '$LOGO' not found: using the default one."
[ -e "$DATA/icons/hicolor/scalable/apps/lunaria-start.svg" ] || [ -e "$DATA/icons/hicolor/256x256/apps/lunaria-start.png" ] \
  || cp -f "$HERE/icons/lunaria-start.svg" "$DATA/icons/hicolor/scalable/apps/"

# Keep the pinned apps in the new layout
if [ -n "$LAUNCHERS" ]; then
  for js in "$DATA"/plasma/look-and-feel/org.lunaria.desktop*/contents/layouts/org.kde.plasma.desktop-layout.js; do
    esc="$(printf '%s' "$LAUNCHERS" | sed 's/[\\"&|]/\\&/g')"
    sed -i "s|^var savedLaunchers = \"\";|var savedLaunchers = \"$esc\";|" "$js"
  done
  say "Keeping your pinned taskbar apps."
fi

# ------------------------------------------------------------ global theme
if [ "$VARIANT" = dark ]; then
  LNF=org.lunaria.desktop.dark; SCHEME=LunariaDark; DECO=LunariaDark; ICONS=$ICONS_DARK
  KVANTUM=KvLunariaDark; WALL=LunariaArcNight; LOCK=LunariaArcNight
else
  LNF=org.lunaria.desktop; SCHEME=LunariaLight; DECO=Lunaria; ICONS=$ICONS_LIGHT
  KVANTUM=KvLunaria; WALL=LunariaArc; LOCK=LunariaArcNight
fi

# A running Plasma only knows the widgets it found at startup: restart it so the
# layout script can place the widgets installed above.
if [ "$RESET_LAYOUT" = 1 ] && [ "$NEW_WIDGETS" = 1 ] && pgrep -u "$(id -u)" -x plasmashell >/dev/null; then
  say "Restarting Plasma to load the Lunaria widgets…"
  if have kquitapp6; then kquitapp6 plasmashell >/dev/null 2>&1 || true; else pkill -u "$(id -u)" -x plasmashell || true; fi
  for _ in $(seq 20); do pgrep -u "$(id -u)" -x plasmashell >/dev/null || break; sleep 0.5; done
  if have kstart; then kstart plasmashell >/dev/null 2>&1; else (setsid plasmashell >/dev/null 2>&1 &); fi
  for _ in $(seq 40); do
    busctl --user status org.kde.plasmashell >/dev/null 2>&1 && break
    qdbus6 org.kde.plasmashell /PlasmaShell >/dev/null 2>&1 && break
    sleep 0.5
  done
  sleep 2
fi

say "Applying the global theme ($LNF)…"
if [ "$RESET_LAYOUT" = 1 ]; then
  plasma-apply-lookandfeel -a "$LNF" --resetLayout
else
  plasma-apply-lookandfeel -a "$LNF"
fi
plasma-apply-colorscheme "$SCHEME" >/dev/null 2>&1 || true
plasma-apply-desktoptheme lunaria >/dev/null 2>&1 || true
have plasma-apply-cursortheme && plasma-apply-cursortheme "$CURSOR" >/dev/null 2>&1 || true
have plasma-apply-wallpaperimage && plasma-apply-wallpaperimage "$DATA/wallpapers/$WALL" >/dev/null 2>&1 || true
k() { kwriteconfig6 "$@"; }
k --file kdeglobals --group Icons --key Theme "$ICONS"
# Loading screen shown while the desktop starts (Lunaria orb, light or dark)
k --file ksplashrc --group KSplash --key Engine KSplashQML
k --file ksplashrc --group KSplash --key Theme "$LNF"

# App style: Kvantum (rounded, flat, blue accent) when installed, Breeze otherwise
if has_lib 'qt6/plugins/styles/*kvantum'; then
  printf '[General]\ntheme=%s\n' "$KVANTUM" > "$CONF/Kvantum/kvantum.kvconfig"
  k --file kdeglobals --group KDE --key widgetStyle kvantum
else
  warn "Kvantum is not installed: apps keep the Breeze style."
  k --file kdeglobals --group KDE --key widgetStyle Breeze
fi

# ------------------------------------------------------------ fine tuning
say "Fonts, windows, effects and animations…"
f() { printf '%s,%s,-1,5,%s,0,0,0,0,0,0,0,0,0,0,1' "$1" "$2" "$3"; }
k --file kdeglobals --group General --key font                 "$(f "$UI_FONT" 10 400)"
k --file kdeglobals --group General --key menuFont             "$(f "$UI_FONT" 10 400)"
k --file kdeglobals --group General --key toolBarFont          "$(f "$UI_FONT" 10 400)"
k --file kdeglobals --group General --key smallestReadableFont "$(f "$UI_FONT" 8 400)"
k --file kdeglobals --group WM      --key activeFont           "$(f "$UI_FONT" 10 600)"
has_font "JetBrains Mono" && \
  k --file kdeglobals --group General --key fixed "$(f "JetBrains Mono" 10 400)"

# Windows: monochrome buttons on the right (minimize, maximize, close)
k --file kwinrc --group org.kde.kdecoration2 --key library org.kde.kwin.aurorae
k --file kwinrc --group org.kde.kdecoration2 --key theme "__aurorae__svg__$DECO"
k --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnLeft ""
k --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnRight "IAX"
# Normal, not None: Aurorae only draws the bottom of the frame (round corners and
# light rim) when windows have a border. Maximized windows have none either way.
k --file kwinrc --group org.kde.kdecoration2 --key BorderSize Normal
k --file kwinrc --group org.kde.kdecoration2 --key BorderSizeAuto false
has_lib 'plugins/org.kde.kdecoration*/*aurorae' || warn "The Aurorae decoration engine is missing: windows keep Breeze buttons. Install the 'aurorae' / 'kwin-style-aurorae' package."

# Effects: Lunaria open/close and minimize animations, strong blur, smooth popups
k --file kwinrc --group Plugins --key lunaria_openEnabled true
k --file kwinrc --group Plugins --key lunaria_minimizeEnabled true
k --file kwinrc --group Plugins --key scaleEnabled false
k --file kwinrc --group Plugins --key glideEnabled false
k --file kwinrc --group Plugins --key squashEnabled false
k --file kwinrc --group Plugins --key magiclampEnabled false
k --file kwinrc --group Plugins --key blurEnabled true
k --file kwinrc --group Plugins --key contrastEnabled true
k --file kwinrc --group Plugins --key fadingpopupsEnabled true
k --file kwinrc --group Plugins --key slidingpopupsEnabled true
k --file kwinrc --group Plugins --key maximizeEnabled true
k --file kwinrc --group Plugins --key dimscreenEnabled true
k --file kwinrc --group Plugins --key slideEnabled true
k --file kwinrc --group Plugins --key overviewEnabled true
k --file kwinrc --group Effect-blur --key BlurStrength 13
k --file kwinrc --group Effect-blur --key NoiseStrength 2
k --file kwinrc --group Effect-slide --key HorizontalGap 48
k --file kwinrc --group Effect-slide --key SlideBackground false
k --file kdeglobals --group KDE --key AnimationDurationFactor 1

k --file konsolerc --group "Desktop Entry" --key DefaultProfile Lunaria.profile

# KRunner (Alt+Space): a floating search box in the middle of the screen
k --file krunnerrc --group General --key FreeFloating true

# ------------------------------------------------------------ shortcuts
# Meta alone opens the Index launcher (Plasma's "Activate Application
# Launcher"), Alt+Space opens KRunner, and nothing else listens to either key.
# Lunaria 1.5 gave Alt+Space to the launcher widget and Meta to the Overview:
# undo that in the files, then live through kglobalaccel, which keeps its
# shortcuts in memory and would write the old ones back.
say "Shortcuts: Meta opens the launcher, Alt+Space opens KRunner…"
k_tab=$'\t'
if [ "$(kreadconfig6 --file kglobalshortcutsrc --group services --group org.kde.krunner.desktop \
        --key _launch 2>/dev/null)" = "Alt+F2${k_tab}Search" ]; then
  k --file kglobalshortcutsrc --group services --group org.kde.krunner.desktop --key _launch --delete
fi
if [ "$(kreadconfig6 --file kwinrc --group ModifierOnlyShortcuts --key Meta 2>/dev/null)" = \
     "org.kde.kglobalaccel,/component/kwin,org.kde.kglobalaccel.Component,invokeShortcut,Overview" ]; then
  k --file kwinrc --group ModifierOnlyShortcuts --key Meta --delete
fi
# no widget shortcut on the launcher (kept layouts may still have Alt+Space)
if [ -n "$QDBUS" ]; then
  "$QDBUS" org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript \
    'panels().forEach(function (p) { p.widgets("org.lunaria.index").forEach(function (w) { w.globalShortcut = ""; }); });' \
    >/dev/null 2>&1 || true
fi

# System tray: hide the system icons the Lunaria pills replace, also in kept
# layouts and in bars set up by Lunaria 1.8.2 and older (on Plasma 6.0 to 6.4
# the tray keeps its settings in a containment of its own, which they missed)
if [ -n "$QDBUS" ]; then
  say "System tray: hiding the icons the Lunaria pills replace…"
  "$QDBUS" org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript '
var hidden = ["org.kde.plasma.networkmanagement", "org.kde.plasma.battery",
  "org.kde.plasma.mediacontroller", "org.kde.plasma.bluetooth", "org.kde.plasma.volume",
  "org.kde.plasma.notifications", "org.kde.plasma.clipboard", "org.kde.plasma.devicenotifier",
  "org.kde.plasma.keyboardlayout", "org.kde.plasma.keyboardindicator",
  "org.kde.plasma.cameraindicator", "org.kde.plasma.manage-inputmethod", "org.kde.kscreen",
  "org.kde.plasma.brightness", "org.kde.plasma.printmanager"];
panels().forEach(function (p) {
  if (p.widgets("org.lunaria.activitybar").length === 0) return;
  p.widgets("org.kde.plasma.systemtray").forEach(function (tray) {
    var conf = tray;
    tray.currentConfigGroup = [];
    var id = tray.readConfig("SystrayContainmentId", 0);
    if (id) { var inner = desktopById(id); if (inner) conf = inner; }
    conf.currentConfigGroup = ["General"];
    conf.writeConfig("hiddenItems", hidden);
    conf.writeConfig("shownItems", []);
  });
});' >/dev/null 2>&1 || warn "Could not hide the system tray icons: they stay in the bar."
fi

KEY_META=16777250        # Qt key codes: Meta
KEY_ALT_SPACE=134217760  # Alt+Space
KEY_ALT_F1=150994992     # Alt+F1
KEY_ALT_F2=150994993     # Alt+F2
KEY_SEARCH=16777362      # Search key
gaccel() { busctl --user call org.kde.kglobalaccel /kglobalaccel org.kde.KGlobalAccel "$@" 2>/dev/null; }
# gaccel_set COMPONENT ACTION KEY...: set the keys of an action
gaccel_set() {
  local comp="$1" action="$2"; shift 2
  gaccel setForeignShortcut asai 4 "$comp" "$action" "" "" "$#" "$@" >/dev/null || true
}
# gaccel_free KEY COMPONENT ACTION: take KEY away from every other action
gaccel_free() {
  local out i n comp action keys k
  local -a t
  out="$(gaccel getGlobalShortcutsByKey i "$1")" || return 0
  # a(ssssssaiai) COUNT then, per action: name, friendly name, component,
  # component friendly name, context, context friendly name, keys, default keys
  mapfile -t t < <(printf '%s\n' "$out" | xargs -n1 2>/dev/null)
  i=2
  while [ "$i" -lt "${#t[@]}" ]; do
    action="${t[$i]}"; comp="${t[$((i + 2))]}"
    i=$((i + 6)); n="${t[$i]}"
    keys=()
    for k in "${t[@]:$((i + 1)):$n}"; do [ "$k" != "$1" ] && [ "$k" != 0 ] && keys+=("$k"); done
    i=$((i + 1 + n)); n="${t[$i]}"; i=$((i + 1 + n))
    [ "$comp" = "$2" ] && [ "$action" = "$3" ] && continue
    gaccel_set "$comp" "$action" "${keys[@]}"
  done
}
if have busctl && gaccel allComponents >/dev/null; then
  gaccel_free "$KEY_ALT_SPACE" org.kde.krunner.desktop _launch
  gaccel_free "$KEY_META" plasmashell "activate application launcher"
  gaccel_set org.kde.krunner.desktop _launch "$KEY_ALT_SPACE" "$KEY_ALT_F2" "$KEY_SEARCH"
  gaccel_set plasmashell "activate application launcher" "$KEY_META" "$KEY_ALT_F1"
fi

# Lunaria lock screen: Plasma 6 reads it from the shell package, so a script
# run at each login (plasma-workspace/env) overlays a copy of that package.
mkdir -p "$DATA/lunaria-lockscreen" "$CONF/plasma-workspace/env"
cp -f "$HERE"/lockscreen/*.qml "$DATA/lunaria-lockscreen/"
# clock style chosen with set-clock-style.sh, kept across reinstalls
CLOCK_STYLE="$(cat "$CONF/lunaria-clock-style" 2>/dev/null || echo bold)"
case "$CLOCK_STYLE" in bold|classic|inverted|stacked|text|one) ;; *) CLOCK_STYLE=bold ;; esac
sed -i "s|^    property string clockStyle:.*|    property string clockStyle: \"$CLOCK_STYLE\"|" \
  "$DATA/lunaria-lockscreen/LockScreen.qml"
cp -f "$HERE/lockscreen/lunaria-lockscreen.sh" "$CONF/plasma-workspace/env/"
# shellcheck disable=SC1091
. "$CONF/plasma-workspace/env/lunaria-lockscreen.sh"

# Lock screen with the Clouds wallpaper
k --file kscreenlockerrc --group Greeter --key WallpaperPlugin org.kde.image
k --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General \
  --key Image "file://$DATA/wallpapers/$LOCK"

# Login screen (SDDM): installed system-wide, so it needs sudo. The previous
# theme is kept in ~/.config/lunaria-sddm-previous for uninstall.sh.
SDDM_THEMES=/usr/share/sddm/themes
if [ "$SDDM" = 1 ] && [ "$PACKAGES" = 1 ] && { have sddm || [ -d /usr/share/sddm ]; } && have sudo; then
  say "Login screen (SDDM): sudo may ask for your password…"
  SDDM_CONF=/etc/sddm.conf.d/kde_settings.conf
  # read after kde_settings.conf (alphabetical order), so its value wins
  SDDM_NO_OSK=/etc/sddm.conf.d/lunaria.conf
  tmp="$(mktemp -d)"
  cp -r "$HERE/sddm/lunaria" "$tmp/lunaria"
  cp "$DATA/wallpapers/$LOCK/contents/images/3840x2160.png" "$tmp/lunaria/background.png" 2>/dev/null \
    || cp "$HERE/wallpapers/$LOCK/contents/images/3840x2160.png" "$tmp/lunaria/background.png" 2>/dev/null || true
  # the login screen runs as another user: it gets its own copy of the font
  mkdir -p "$tmp/lunaria/fonts"
  fc-list "$UI_FONT" file 2>/dev/null | sed 's/: *$//' | grep -vi italic | while IFS= read -r ff; do
    [ -f "$ff" ] && cp "$ff" "$tmp/lunaria/fonts/"
  done
  files="$(cd "$tmp/lunaria" && find fonts -type f \( -iname '*.ttf' -o -iname '*.otf' \) | sort | paste -sd ';' -)"
  sed -i -e "s/^font=.*/font=$UI_FONT/" -e "s|^fontFiles=.*|fontFiles=$files|" \
    -e "s/^clockStyle=.*/clockStyle=$CLOCK_STYLE/" "$tmp/lunaria/theme.conf"
  prev="$(kreadconfig6 --file "$SDDM_CONF" --group Theme --key Current 2>/dev/null || true)"
  if sudo sh -c "mkdir -p '$SDDM_THEMES' && rm -rf '$SDDM_THEMES/lunaria' && cp -r '$tmp/lunaria' '$SDDM_THEMES/lunaria' \
       && chmod -R a+rX '$SDDM_THEMES/lunaria' && mkdir -p /etc/sddm.conf.d" \
     && sudo kwriteconfig6 --file "$SDDM_CONF" --group Theme --key Current lunaria \
     && sudo chmod 644 "$SDDM_CONF" \
     && printf '%s\n' "# Written by Lunaria: no on-screen keyboard on the login screen" \
          "# (SDDM shows Qt's virtual keyboard by default as soon as the" \
          "# password field gets focus). Removed by uninstall.sh." \
          "[General]" "InputMethod=" | sudo tee "$SDDM_NO_OSK" >/dev/null \
     && sudo chmod 644 "$SDDM_NO_OSK"; then
    [ "$prev" = lunaria ] || [ -f "$CONF/lunaria-sddm-previous" ] || printf '%s\n' "$prev" > "$CONF/lunaria-sddm-previous"
  else
    warn "The login screen was not changed (sudo refused or failed)."
  fi
  rm -rf "$tmp"
fi

# Plasma 6.5+: automatic light/dark switching between both variants
k --file kdeglobals --group KDE --key DefaultLightLookAndFeel org.lunaria.desktop
k --file kdeglobals --group KDE --key DefaultDarkLookAndFeel  org.lunaria.desktop.dark

# ------------------------------------------------------------ reload
[ -n "$QDBUS" ] && "$QDBUS" org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
have gtk-update-icon-cache && gtk-update-icon-cache -q "$DATA/icons/hicolor" 2>/dev/null || true

say "Done! Log out and back in to apply everything."
say "Icons: $ICONS · Cursor: $CURSOR · Font: $UI_FONT · Loading screen: $LNF"
say "To undo: $HERE/uninstall.sh"

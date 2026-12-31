# shellcheck shell=bash
# Look of the Qt apps: color schemes and the Kvantum style.
packages apt qt6-style-kvantum
packages dnf kvantum
packages pacman kvantum
packages zypper kvantum-qt6
config_files Kvantum

# Apps made with Kirigami. In recent KDE Frameworks (seen with 6.33), Kvantum draws the rows
# of their lists, and the selected one is always written in white.
APP_STYLE_KIRIGAMI="systemsettings,kcmshell6,kinfocenter,plasma-discover,plasma-systemmonitor,plasmawindowed"
APP_STYLE_KIRIGAMI+=",plasma-welcome,xdg-desktop-portal-kde,elisa,haruna,kdeconnect-app,kdeconnect-settings"
APP_STYLE_KIRIGAMI+=",merkuro-calendar,merkuro-contact,merkuro-mail,neochat,tokodon,alligator,kasts,koko,kalk"
APP_STYLE_KIRIGAMI+=",kclock,kweather,krecorder,itinerary,marknote,angelfish,arianna,audiotube,plasmatube,skanpage"

app_style_files() {
  mkdir -p "$DATA/color-schemes"
  cp -f "$HERE"/color-schemes/*.colors "$DATA/color-schemes/"
  copy_dirs "$HERE/kvantum" "$CONF/Kvantum"
}

app_style_apply() {
  plasma-apply-colorscheme "$(by_variant LunariaLight LunariaDark)" >/dev/null 2>&1 || true
  # Always the light names: the "kvantum-dark" style adds "Dark" to them by
  # itself. The global themes choose between the two styles, so the apps follow
  # a light/dark switch. Dolphin has its own variant (files on a rounded card).
  printf '[General]\ntheme=KvLunaria\n\n[Applications]\nKvLunariaFiles=dolphin\nKvLunariaKirigami=%s\n' \
    "$APP_STYLE_KIRIGAMI" > "$CONF/Kvantum/kvantum.kvconfig"
  # Kvantum (rounded, flat, blue accent) when installed, Breeze otherwise
  if has_lib 'qt6/plugins/styles/*kvantum'; then
    k --file kdeglobals --group KDE --key widgetStyle "$(by_variant kvantum kvantum-dark)"
  else
    warn "Kvantum is not installed: apps keep the Breeze style."
    k --file kdeglobals --group KDE --key widgetStyle Breeze
  fi
}

app_style_remove() {
  if [ -z "$BACKUP" ]; then k --file kdeglobals --group KDE --key widgetStyle Breeze; fi
  # the choice of a style that is about to go, unless the backup had its own
  if grep -qs '^theme=KvLunaria' "$CONF/Kvantum/kvantum.kvconfig"; then
    rm -f "$CONF/Kvantum/kvantum.kvconfig"
  fi
  rm -rf "$CONF/Kvantum/KvLunaria" "$CONF/Kvantum/KvLunariaDark" \
         "$CONF/Kvantum/KvLunariaFiles" "$CONF/Kvantum/KvLunariaFilesDark" \
         "$CONF/Kvantum/KvLunariaKirigami" "$CONF/Kvantum/KvLunariaKirigamiDark" \
         "$DATA/color-schemes/LunariaDark.colors" "$DATA/color-schemes/LunariaLight.colors"
  if [ -d "$CONF/Kvantum" ]; then rmdir --ignore-fail-on-non-empty "$CONF/Kvantum"; fi
}

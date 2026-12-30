# shellcheck shell=bash
# Look of the Qt apps: color schemes and the Kvantum style.
packages apt qt6-style-kvantum
packages dnf kvantum
packages pacman kvantum
packages zypper kvantum-qt6
config_files Kvantum

app_style_files() {
  mkdir -p "$DATA/color-schemes"
  cp -f "$HERE"/color-schemes/*.colors "$DATA/color-schemes/"
  copy_dirs "$HERE/kvantum" "$CONF/Kvantum"
}

app_style_apply() {
  plasma-apply-colorscheme "$(by_variant LunariaLight LunariaDark)" >/dev/null 2>&1 || true
  # Kvantum (rounded, flat, blue accent) when installed, Breeze otherwise
  if has_lib 'qt6/plugins/styles/*kvantum'; then
    # Dolphin has its own variant, with the files on a rounded card
    printf '[General]\ntheme=%s\n\n[Applications]\n%s=dolphin\n' "$(by_variant KvLunaria KvLunariaDark)" \
      "$(by_variant KvLunariaFiles KvLunariaFilesDark)" > "$CONF/Kvantum/kvantum.kvconfig"
    k --file kdeglobals --group KDE --key widgetStyle kvantum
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
         "$DATA/color-schemes/LunariaDark.colors" "$DATA/color-schemes/LunariaLight.colors"
  if [ -d "$CONF/Kvantum" ]; then rmdir --ignore-fail-on-non-empty "$CONF/Kvantum"; fi
}

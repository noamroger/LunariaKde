# shellcheck shell=bash
# From startup to shutdown: loading, lock, logout and login (SDDM) screens.
SDDM=1
SDDM_THEMES=/usr/share/sddm/themes
SDDM_CONF=/etc/sddm.conf.d/kde_settings.conf
# read after kde_settings.conf (alphabetical order), so its value wins
SDDM_NO_OSK=/etc/sddm.conf.d/lunaria.conf
SESSION_WALLPAPER=LunariaArcNight
CLOCK_STYLE=bold
config_files ksplashrc kscreenlockerrc
add_flag --no-sddm SDDM 0 "keep your login screen (the Lunaria one needs sudo)"
remember SDDM

session_files() {
  # clock style chosen with set-clock-style.sh, kept across reinstalls
  CLOCK_STYLE="$(cat "$CONF/lunaria-clock-style" 2>/dev/null || echo bold)"
  case "$CLOCK_STYLE" in bold|classic|inverted|stacked|text|one) ;; *) CLOCK_STYLE=bold ;; esac
  # Plasma 6 reads the lock screen from its shell package
  shell_overlay "$HERE/lockscreen" contents/lockscreen
  # The logout screen comes with the global theme (contents/logout); newer
  # versions of Plasma read it from the shell package instead
  shell_overlay "$HERE/look-and-feel/org.lunaria.desktop/contents/logout" contents/logout
  sed -i "s|^    property string clockStyle:.*|    property string clockStyle: \"$CLOCK_STYLE\"|" \
    "$SHELL_OVERLAY/contents/lockscreen/LockScreen.qml"
}

session_apply() {
  # Loading screen shown while the desktop starts (Lunaria orb, light or dark)
  k --file ksplashrc --group KSplash --key Engine KSplashQML
  k --file ksplashrc --group KSplash --key Theme "$LNF"

  k --file kscreenlockerrc --group Greeter --key WallpaperPlugin org.kde.image
  k --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General \
    --key Image "file://$DATA/wallpapers/$SESSION_WALLPAPER"

  if [ "$SDDM" = 1 ] && [ "$PACKAGES" = 1 ] && { have sddm || [ -d /usr/share/sddm ]; } && have sudo; then
    install_sddm_theme
  fi
}

# Installed system-wide, so it needs sudo. The previous theme is kept in
# ~/.config/lunaria-sddm-previous for uninstall.sh.
install_sddm_theme() {
  local tmp="$TMP/sddm" ff files prev
  say "Login screen (SDDM): sudo may ask for your password…"
  mkdir -p "$tmp"
  cp -R "$HERE/sddm/lunaria" "$tmp/lunaria"
  cp "$DATA/wallpapers/$SESSION_WALLPAPER/contents/images/3840x2160.png" "$tmp/lunaria/background.png" 2>/dev/null || true
  # the login screen runs as another user: it gets its own copy of the font
  mkdir -p "$tmp/lunaria/fonts"
  fc-list "$UI_FONT" file 2>/dev/null | sed 's/: *$//' | grep -vi italic | while IFS= read -r ff; do
    [ ! -f "$ff" ] || cp "$ff" "$tmp/lunaria/fonts/"
  done || true
  files="$(cd "$tmp/lunaria" && find fonts -type f \( -iname '*.ttf' -o -iname '*.otf' \) | sort | paste -sd ';' -)"
  sed -i -e "s/^font=.*/font=$UI_FONT/" -e "s|^fontFiles=.*|fontFiles=$files|" \
    -e "s/^clockStyle=.*/clockStyle=$CLOCK_STYLE/" \
    -e "s/^accent=.*/accent=$(look_accent_now)/" "$tmp/lunaria/theme.conf"
  prev="$(kread --file "$SDDM_CONF" --group Theme --key Current)"
  if sudo sh -c "mkdir -p '$SDDM_THEMES' && rm -rf '$SDDM_THEMES/lunaria' && cp -R '$tmp/lunaria' '$SDDM_THEMES/lunaria' \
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
}

session_remove() {
  local prev
  # Loading screen: back to Breeze when it still points to Lunaria
  case "$(kread --file ksplashrc --group KSplash --key Theme)" in
    org.lunaria.*) k --file ksplashrc --group KSplash --key Theme org.kde.breeze.desktop ;;
  esac
  # Login screen: back to the previous SDDM theme (asks for sudo)
  if [ -d "$SDDM_THEMES/lunaria" ] && have sudo; then
    prev="$(cat "$CONF/lunaria-sddm-previous" 2>/dev/null || true)"
    echo "Restoring the login screen (sudo may ask for your password)"
    if [ -n "$prev" ]; then
      sudo kwriteconfig6 --file "$SDDM_CONF" --group Theme --key Current "$prev" || true
    else
      sudo kwriteconfig6 --file "$SDDM_CONF" --group Theme --key Current --delete || true
    fi
    sudo rm -rf "$SDDM_THEMES/lunaria" "$SDDM_NO_OSK" || true
    rm -f "$CONF/lunaria-sddm-previous"
  fi
}

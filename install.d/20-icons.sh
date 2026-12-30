# shellcheck shell=bash
# Icon theme (Lunaria, or WhiteSur / Papirus with --no-icons) and the launcher logo.
ICONS_LIGHT=breeze
ICONS_DARK=breeze-dark
ICONS="$ICONS_LIGHT"
LUNARIA_ICONS=1
add_flag --no-icons LUNARIA_ICONS 0 "WhiteSur (or Papirus) icons, not the Lunaria icon set"
remember LUNARIA_ICONS
add_option --logo LOGO "" NAME "launcher logo: sparkle (default), orbit, crescent, halo, classic, or a .svg/.png file"

icons_theme_installed() { # icons_theme_installed <folder name>
  [ -d "$DATA/icons/$1" ] || [ -d "/usr/share/icons/$1" ]
}

icons_fetch() {
  # The Lunaria set needs no other pack: Breeze, part of Plasma, has the rest
  if [ "$LUNARIA_ICONS" = 1 ]; then return 0; fi
  if icons_theme_installed Papirus-Light; then ICONS_LIGHT=Papirus-Light; ICONS_DARK=Papirus-Dark; fi
  if [ -d "$DATA/icons/WhiteSur" ]; then
    ICONS_LIGHT=WhiteSur; ICONS_DARK=WhiteSur-dark
  elif can_download && have git; then
    say "WhiteSur icons…"
    if git clone -q --depth 1 https://github.com/vinceliuice/WhiteSur-icon-theme.git "$TMP/whitesur" \
       && (cd "$TMP/whitesur" && ./install.sh -d "$DATA/icons" >/dev/null); then
      ICONS_LIGHT=WhiteSur; ICONS_DARK=WhiteSur-dark
    else
      warn "WhiteSur not installed: using ${ICONS_LIGHT%-Light} icons."
    fi
  fi
  # some WhiteSur installs only have the light variant
  if [ "$ICONS_DARK" = WhiteSur-dark ] && [ ! -d "$DATA/icons/WhiteSur-dark" ]; then ICONS_DARK=WhiteSur; fi
}

# The same drawings for both variants. Each copy falls back to the Breeze icons
# of its colours for what Lunaria does not draw. Applications that bring their
# own icon (Firefox, Discord...) keep it.
install_icon_theme() { # install_icon_theme <folder> <display name> <fallbacks>
  local dest="$DATA/icons/$1"
  local -a fallbacks
  rm -rf "$dest"
  mkdir -p "$DATA/icons"
  cp -R "$HERE/icon-theme/Lunaria" "$dest"
  sed -i -e "s/^Name=.*/Name=$2/" -e "s/^Inherits=.*/Inherits=$3,hicolor/" "$dest/index.theme"
  # light symbols on the dark variant (KDE recolours them anyway, GTK does not)
  if [ "$1" = Lunaria-Dark ]; then
    find "$dest/status" "$dest/symbols" -type f -name '*.svg' -exec sed -i 's/color:#232629/color:#F2F4F7/' {} +
  fi
  # status, action and other icons the fallback themes draw keep their own
  # look instead of a Lunaria drawing with a similar name (see the script)
  IFS=, read -r -a fallbacks <<< "$3,hicolor"
  "$HERE/icon-theme/link-fallbacks.sh" "$dest" "${fallbacks[@]}" >/dev/null || warn "Icon fallbacks not linked for $1."
}

icons_files() {
  local apps="$DATA/icons/hicolor/scalable/apps"
  mkdir -p "$apps"
  if [ "$LUNARIA_ICONS" = 1 ] && [ -f "$HERE/icon-theme/Lunaria/index.theme" ]; then
    install_icon_theme Lunaria "Lunaria" breeze
    install_icon_theme Lunaria-Dark "Lunaria Dark" breeze-dark,breeze
    ICONS_LIGHT=Lunaria; ICONS_DARK=Lunaria-Dark
  fi
  ICONS="$(by_variant "$ICONS_LIGHT" "$ICONS_DARK")"

  # Launcher logo: a built-in name or the user's own file, or the last choice
  if [ -z "$LOGO" ]; then LOGO="$(kread --file "$LUNARIA_RC" --group Look --key Logo)"; fi
  "$HERE/set-logo.sh" "${LOGO:-sparkle}" --no-reload || warn "Logo '$LOGO' not found: using the default one."
  if [ ! -e "$apps/lunaria-start.svg" ] && [ ! -e "$DATA/icons/hicolor/256x256/apps/lunaria-start.png" ]; then
    cp -f "$HERE/icons/lunaria-start.svg" "$apps/"
  fi
}

icons_apply() {
  k --file kdeglobals --group Icons --key Theme "$ICONS"
}

icons_finish() {
  if have gtk-update-icon-cache; then gtk-update-icon-cache -q "$DATA/icons/hicolor" 2>/dev/null || true; fi
}

icons_remove() {
  case "$(kread --file kdeglobals --group Icons --key Theme)" in
    Lunaria|Lunaria-Dark) k --file kdeglobals --group Icons --key Theme breeze ;;
  esac
  # WhiteSur stays installed (other themes can use it). To remove it too:
  #   rm -rf ~/.local/share/icons/WhiteSur*
  rm -rf "$DATA/icons/Lunaria" "$DATA/icons/Lunaria-Dark" \
         "$DATA/icons/hicolor/256x256/apps/lunaria-start.png" \
         "$DATA/icons/hicolor/scalable/apps/lunaria-start.svg"
}

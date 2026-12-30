# shellcheck shell=bash
# Fonts: DM Sans for the interface, JetBrains Mono for code and terminals.
UI_FONT=Inter
packages apt fonts-inter fonts-jetbrains-mono
packages dnf rsms-inter-fonts jetbrains-mono-fonts
packages pacman inter-font ttf-jetbrains-mono
packages zypper google-inter-fonts jetbrains-mono-fonts

fonts_fetch() {
  # DM Sans: closest to the font in the videos
  local url=https://raw.githubusercontent.com/google/fonts/main/ofl/dmsans
  if has_font "DM Sans"; then
    UI_FONT="DM Sans"
  elif can_download; then
    say "DM Sans font…"
    mkdir -p "$DATA/fonts"
    if curl -fsSL "$url/DMSans%5Bopsz,wght%5D.ttf" -o "$DATA/fonts/DMSans.ttf" \
       && curl -fsSL "$url/DMSans-Italic%5Bopsz,wght%5D.ttf" -o "$DATA/fonts/DMSans-Italic.ttf"; then
      fc-cache -f "$DATA/fonts" >/dev/null 2>&1 || true
      UI_FONT="DM Sans"
    else
      rm -f "$DATA/fonts/DMSans.ttf" "$DATA/fonts/DMSans-Italic.ttf"
      warn "DM Sans not downloaded: using Inter."
    fi
  fi
  has_font "$UI_FONT" || UI_FONT="Noto Sans"
}

# font_value FAMILY SIZE WEIGHT: a font as KDE writes it
font_value() { printf '%s,%s,-1,5,%s,0,0,0,0,0,0,0,0,0,0,1' "$1" "$2" "$3"; }

fonts_apply() {
  say "Fonts, windows, effects and animations…"
  k --file kdeglobals --group General --key font                 "$(font_value "$UI_FONT" 10 400)"
  k --file kdeglobals --group General --key menuFont             "$(font_value "$UI_FONT" 10 400)"
  k --file kdeglobals --group General --key toolBarFont          "$(font_value "$UI_FONT" 10 400)"
  k --file kdeglobals --group General --key smallestReadableFont "$(font_value "$UI_FONT" 8 400)"
  if has_font "JetBrains Mono"; then
    k --file kdeglobals --group General --key fixed "$(font_value "JetBrains Mono" 10 400)"
  fi
}

fonts_remove() {
  # DM Sans stays installed (other themes can use it). To remove it too:
  #   rm -rf ~/.local/share/fonts/DMSans*.ttf
  local key
  in_backup kdeglobals && return 0
  # the user had no settings of their own: Plasma's default fonts
  for key in font menuFont toolBarFont smallestReadableFont fixed; do
    case "$(kread --file kdeglobals --group General --key "$key")" in
      "DM Sans"*|Inter*|"JetBrains Mono"*) k --file kdeglobals --group General --key "$key" --delete ;;
    esac
  done
}

# shellcheck shell=bash
# Global themes (look-and-feel packages): applying one sets the bar layout.
LNF=org.lunaria.desktop
RESET_LAYOUT=1
add_flag --keep-layout RESET_LAYOUT 0 "keep your current panels"
remember RESET_LAYOUT

GLOBAL_THEME_AUTO=0   # 1: the automatic light/dark mode is on and stays on

global_theme_files() {
  if [ "$VARIANT_KEPT" = 1 ] && [ "$(kread --file kdeglobals --group KDE --key AutomaticLookAndFeel)" = true ]; then GLOBAL_THEME_AUTO=1; fi
  LNF="$(by_variant org.lunaria.desktop org.lunaria.desktop.dark)"
  copy_dirs "$HERE/look-and-feel" "$DATA/plasma/look-and-feel"
}

global_theme_apply() {
  # A running Plasma only knows the widgets it found at startup: restart it so
  # the layout script can place the new ones.
  if [ "$RESET_LAYOUT" = 1 ] && [ "$RESTART_SHELL" = 1 ] && shell_running; then
    say "Restarting Plasma to load the Lunaria widgets…"
    restart_shell
  fi
  say "Applying the global theme ($LNF)…"
  local -a options=()
  if [ "$RESET_LAYOUT" = 1 ]; then options+=(--resetLayout); fi
  if [ "$GLOBAL_THEME_AUTO" = 1 ]; then options+=(--keep-auto); fi   # Plasma 6.5+, as is this mode
  plasma-apply-lookandfeel -a "$LNF" ${options[@]+"${options[@]}"}
  # Plasma 6.5+: automatic light/dark switching between both variants
  k --file kdeglobals --group KDE --key DefaultLightLookAndFeel org.lunaria.desktop
  k --file kdeglobals --group KDE --key DefaultDarkLookAndFeel  org.lunaria.desktop.dark
}

global_theme_remove() {
  local key
  # the automatic day/night mode must not look for a theme that is gone
  for key in DefaultLightLookAndFeel DefaultDarkLookAndFeel; do
    case "$(kread --file kdeglobals --group KDE --key "$key")" in
      org.lunaria.desktop*) k --file kdeglobals --group KDE --key "$key" --delete ;;
    esac
  done
  rm -rf "$DATA"/plasma/look-and-feel/org.lunaria.desktop*
}

# shellcheck shell=bash
# GTK apps: a theme for GTK 3 and 4, and the colours of libadwaita, which only
# reads ~/.config/gtk-4.0/gtk.css. Plasma (kde-gtk-config) keeps the colours,
# the font, the icons and the dark mode in step with KDE's settings.
GTK_THEME_FILES=1
GTK_FLATPAK=1
# the portal gives GTK 4 its font and window buttons under Wayland
packages apt kde-config-gtk-style xdg-desktop-portal-gtk
packages dnf kde-gtk-config xdg-desktop-portal-gtk
packages pacman kde-gtk-config xdg-desktop-portal-gtk
packages zypper kde-gtk-config6 xdg-desktop-portal-gtk
config_files gtk-3.0 gtk-4.0
add_flag --no-gtk GTK_THEME_FILES 0 "leave the GTK apps as they are"
add_flag --no-flatpak GTK_FLATPAK 0 "do not let Flatpak apps read the GTK theme"
remember GTK_THEME_FILES GTK_FLATPAK

GTK_IMPORT="@import 'lunaria/lunaria.css';"
GTK_COLORS="@import 'colors.css';"
GTK_THEMES="$HOME/.themes"                      # the one folder Flatpak apps can be shown
GTK_OLD_THEME="$CONF/lunaria-gtk-theme"         # name of the user's theme
GTK_FLATPAK_ADDED="$CONF/lunaria-flatpak"       # permissions added by us, one per line
# shellcheck disable=SC2088  # flatpak expands the ~ itself
GTK_FLATPAK_PATHS=("~/.themes" xdg-config/gtk-3.0 xdg-config/gtk-4.0)

gtk_has_kded() { [ -n "$QDBUS" ] && "$QDBUS" org.kde.GtkConfig /GtkConfig >/dev/null 2>&1; }

gtk_set_theme() { # gtk_set_theme NAME
  local v
  for v in 3.0 4.0; do
    mkdir -p "$CONF/gtk-$v"
    k --file "$CONF/gtk-$v/settings.ini" --group Settings --key gtk-theme-name "$1"
  done
  if have gsettings; then gsettings set org.gnome.desktop.interface gtk-theme "$1" 2>/dev/null || true; fi
  if gtk_has_kded; then "$QDBUS" org.kde.GtkConfig /GtkConfig org.kde.GtkConfig.setGtkTheme "$1" >/dev/null 2>&1 || true; fi
}

# kded only reads the fonts and icons of KDE when the module starts
gtk_reload_kded() {
  gtk_has_kded || return 0
  "$QDBUS" org.kde.kded6 /kded org.kde.kded6.unloadModule gtkconfig >/dev/null 2>&1 || true
  "$QDBUS" org.kde.kded6 /kded org.kde.kded6.loadModule gtkconfig >/dev/null 2>&1 || true
}

# Our line goes first, so that the user's own rules still win.
gtk_libadwaita_files() {
  local dir="$CONF/gtk-4.0" css="$CONF/gtk-4.0/gtk.css" rest=""
  mkdir -p "$dir"
  rm -rf "$dir/lunaria"; cp -R "$HERE/gtk/libadwaita" "$dir/lunaria"
  # a link to another theme: put it aside, we must not write into that theme
  if [ -L "$css" ]; then mv -f "$css" "$css.before-lunaria"; fi
  if [ -f "$css" ]; then rest="$(grep -vxF "$GTK_IMPORT" "$css" || true)"; fi
  case "$rest" in *"$GTK_COLORS"*) ;; *) rest="$rest"$'\n'"$GTK_COLORS" ;; esac
  printf '%s\n%s\n' "$GTK_IMPORT" "$rest" | sed '/./,$!d' > "$css"
  # without KDE's module, nobody else writes the colours
  if [ ! -f "$dir/colors.css" ] || cmp -s "$dir/colors.css" "$HERE/gtk/colors-light.css" \
     || cmp -s "$dir/colors.css" "$HERE/gtk/colors-dark.css"; then
    cp -f "$HERE/gtk/colors-$VARIANT.css" "$dir/colors.css"
  fi
}

gtk_flatpak_allow() {
  local path file="${FLATPAK_USER_DIR:-$DATA/flatpak}/overrides/global"
  have flatpak || return 0
  for path in "${GTK_FLATPAK_PATHS[@]}"; do
    if grep -s '^filesystems=' "$file" | sed 's/^filesystems=//' | tr ';' '\n' | grep -qE "^!?$path(:.*)?$"; then continue; fi
    if flatpak override --user "--filesystem=$path:ro" 2>/dev/null; then echo "$path:ro" >> "$GTK_FLATPAK_ADDED"; fi
  done
}

gtk_flatpak_forget() {
  local file="${FLATPAK_USER_DIR:-$DATA/flatpak}/overrides/global"
  if [ -f "$GTK_FLATPAK_ADDED" ] && [ -f "$file" ]; then
    awk 'NR == FNR { ours[$0]; next }
         /^filesystems=/ { n = split(substr($0, 13), all, ";"); keep = ""
           for (i = 1; i <= n; i++) if (all[i] != "" && !(all[i] in ours)) keep = keep all[i] ";"
           if (keep != "") print "filesystems=" keep; next }
         { print }' "$GTK_FLATPAK_ADDED" "$file" > "$file.lunaria"
    if grep -q = "$file.lunaria"; then cat "$file.lunaria" > "$file"; else rm -f "$file"; fi
    rm -f "$file.lunaria"
  fi
  rm -f "$GTK_FLATPAK_ADDED"
}

gtk_files() {
  if [ "$GTK_THEME_FILES" = 0 ]; then gtk_remove; return 0; fi   # does nothing without our theme
  copy_dirs "$HERE/gtk/themes" "$GTK_THEMES"
  gtk_libadwaita_files
  if [ "$GTK_FLATPAK" = 1 ]; then gtk_flatpak_allow; else gtk_flatpak_forget; fi
}

gtk_apply() {
  local old v
  if [ "$GTK_THEME_FILES" = 0 ]; then return 0; fi
  old="$(kread --file "$CONF/gtk-3.0/settings.ini" --group Settings --key gtk-theme-name)"
  case "$old" in Lunaria*) ;; *) printf '%s\n' "${old:-Breeze}" > "$GTK_OLD_THEME" ;; esac
  for v in 3.0 4.0; do
    k --file "$CONF/gtk-$v/settings.ini" --group Settings --key gtk-application-prefer-dark-theme "$(by_variant false true)"
  done
  if have gsettings; then
    gsettings set org.gnome.desktop.interface color-scheme "$(by_variant prefer-light prefer-dark)" 2>/dev/null || true
  fi
  gtk_set_theme Lunaria
}

gtk_finish() {
  if [ "$GTK_THEME_FILES" = 1 ]; then gtk_reload_kded; fi
}

gtk_remove() {
  local css="$CONF/gtk-4.0/gtk.css" dir="$CONF/gtk-4.0" old=Breeze c
  if [ -f "$GTK_OLD_THEME" ]; then old="$(cat "$GTK_OLD_THEME")"; fi
  case "$(kread --file "$CONF/gtk-3.0/settings.ini" --group Settings --key gtk-theme-name)" in
    Lunaria*) ;;
    "") ;;
    *) old="$(kread --file "$CONF/gtk-3.0/settings.ini" --group Settings --key gtk-theme-name)" ;;   # from the backup
  esac
  # nothing of ours: leave the user's GTK settings alone
  if [ -d "$dir/lunaria" ] || [ -d "$GTK_THEMES/Lunaria" ]; then
    if [ -f "$css" ] && [ ! -L "$css" ]; then
      sed -i "\\|^$GTK_IMPORT\$|d" "$css"
      for c in light dark; do
        if cmp -s "$dir/colors.css" "$HERE/gtk/colors-$c.css"; then
          rm -f "$dir/colors.css"; sed -i "\\|^$GTK_COLORS\$|d" "$css"
        fi
      done
      if ! grep -q . "$css"; then rm -f "$css"; fi
    fi
    if [ -L "$css.before-lunaria" ]; then mv -f "$css.before-lunaria" "$css"; fi
    rm -rf "$dir/lunaria" "$GTK_THEMES/Lunaria" "$GTK_THEMES/Lunaria-Dark"
    rmdir "$GTK_THEMES" 2>/dev/null || true
    gtk_set_theme "$old"
    gtk_reload_kded
  fi
  gtk_flatpak_forget
  rm -f "$GTK_OLD_THEME"
}

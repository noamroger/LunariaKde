# shellcheck shell=bash
# Single apps: the Konsole profile, the editor theme of Kate, and the layout of
# the KDE apps (toolbars, menus, tabs) after LunariaOS. How it works: apps/README.md.
config_files konsolerc
APP_LAYOUTS=1
add_flag --no-app-layouts APP_LAYOUTS 0 "keep the toolbars and menus of the KDE apps as they are"
remember APP_LAYOUTS

APPS_THEMES="$DATA/org.kde.syntax-highlighting/themes"
# What Lunaria changed, to tell it from the user's own changes and to undo it:
#   rc|file|toolbar:actions      a toolbar
#   key|file|group|key|old|new   a setting (old is empty when it was not set)
APPS_RECORD="$CONF/lunaria-app-layouts"

apps_files() {
  mkdir -p "$DATA/konsole" "$APPS_THEMES"
  cp -f "$HERE"/konsole/Lunaria.profile "$HERE"/konsole/Lunaria.colorscheme "$DATA/konsole/"
  cp -f "$HERE"/apps/editor-themes/*.theme "$APPS_THEMES/"
}

apps_apply() {
  k --file konsolerc --group "Desktop Entry" --key DefaultProfile Lunaria.profile
  if [ "$APP_LAYOUTS" = 1 ]; then
    apps_install_toolbars
    apps_install_settings
  else
    apps_undo_layouts
  fi
}

apps_remove() {
  # back to the default profile, unless the backup had its own
  if [ "$(kread --file konsolerc --group "Desktop Entry" --key DefaultProfile)" = Lunaria.profile ]; then
    k --file konsolerc --group "Desktop Entry" --key DefaultProfile --delete
  fi
  rm -f "$DATA/konsole/Lunaria.profile" "$DATA/konsole/Lunaria.colorscheme" \
        "$APPS_THEMES/lunaria-light.theme" "$APPS_THEMES/lunaria-dark.theme"
  if [ -d "$APPS_THEMES" ]; then rmdir -p --ignore-fail-on-non-empty "$APPS_THEMES"; fi
  apps_undo_layouts
}

# ------------------------------------------------------------ toolbars
# apps_list_toolbars FILE: one line per toolbar, "name:action action | action"
apps_list_toolbars() {
  [ -f "$1" ] || return 0
  awk 'BEGIN { RS = "<" }
    function name(s) { return match(s, /[ \t\r\n]name="[^"]*"/) ? substr(s, RSTART + 7, RLENGTH - 8) : "" }
    /^ToolBar[ \t\r\n>]/ { bar = name($0) ":"; sep = ""; inside = !/\/>/; if (!inside) print bar; next }
    /^\/ToolBar/ { if (inside) print bar; inside = 0; next }
    !inside { next }
    /^Action[ \t\r\n]/ { bar = bar sep name($0); sep = " " }
    /^DefineGroup[ \t\r\n]/ { bar = bar sep "@" name($0); sep = " " }
    /^Separator/ { bar = bar sep "|"; sep = " " }
    /^Spacer/ { bar = bar sep ">"; sep = " " }' "$1"
}
# apps_get_toolbar FILE NAME: the line of this toolbar, empty when the file lacks it
apps_get_toolbar() { apps_list_toolbars "$1" | awk -v n="$2:" 'index($0, n) == 1 { print; exit }'; }
# apps_toolbar_xml FILE NAME: the toolbar as it is written in the file
apps_toolbar_xml() {
  awk -v n="$2" 'BEGIN { RS = "<" }
    /^ToolBar[ \t\r\n>]/ { inside = index($0, " name=\"" n "\"") > 0; if (inside && /\/>/) { printf "<%s", $0; inside = 0 } }
    inside { printf "<%s", $0 }
    /^\/ToolBar/ { inside = 0 }' "$1"
}
# apps_user_actions FILE: the shortcuts, names and icons that the user gave to
# actions. The apps only set a priority themselves.
apps_user_actions() {
  [ -f "$1" ] || return 0
  awk 'BEGIN { RS = "<" }
    /^ActionProperties/ { inside = 1; next }
    /^\/ActionProperties/ { inside = 0 }
    inside && /^Action[ \t\r\n]/ && /[ \t\r\n](shortcut|globalShortcut|icon|iconText|text|toolTip)=/ {
      sub(/>[ \t\r\n]*$/, ">"); printf "    <%s\n", $0 }' "$1"
}
# apps_other_toolbars FILE RC: toolbars that the user edited and Lunaria does not set
apps_other_toolbars() {
  local line name
  while IFS= read -r line; do
    name="${line%%:*}"
    [ -z "$(apps_get_toolbar "$HERE/apps/kxmlgui5/$2" "$name")" ] || continue
    ! grep -qxF "$2 $line" "$HERE/apps/default-toolbars.txt" || continue
    printf '%s\n' "$name"
  done < <(apps_list_toolbars "$1")
}

# apps_write_rc RC yes|no: rewrites the user's file with (yes) or without
# Lunaria's toolbars. It only holds what differs from the app, under version 1:
# KDE completes it with the app's own, newer file the next time the app starts.
apps_write_rc() {
  local file="$DATA/kxmlgui5/$1" ours="$HERE/apps/kxmlgui5/$1" name actions tmp="$TMP_RC"
  actions="$(apps_user_actions "$file")"
  {
    sed -n '1,/^<gui /p' "$ours"
    if [ "$2" = yes ]; then sed '1,/^<gui /d; /^<\/gui>/d' "$ours"; fi
    if [ -f "$file" ]; then
      for name in $(apps_other_toolbars "$file" "$1"); do apps_toolbar_xml "$file" "$name"; done
    fi
    if [ -n "$actions" ]; then printf '  <ActionProperties>\n%s\n  </ActionProperties>\n' "$actions"; fi
    echo '</gui>'
  } > "$tmp"
  if [ "$2" = yes ] || grep -qE '<(ToolBar|Action)[ >]' "$tmp"; then
    mkdir -p "$(dirname "$file")"; cat "$tmp" > "$file"
  else
    rm -f "$file"
    rmdir -p --ignore-fail-on-non-empty "$(dirname "$file")"
  fi
}

# apps_toolbars_are_ours RC FILE: every toolbar of Lunaria is as it was installed
apps_toolbars_are_ours() {
  local line
  while IFS= read -r line; do
    [ "$(apps_get_toolbar "$2" "${line%%:*}")" = "$line" ] || return 1
  done < <(sed -n "s#^rc|$1|##p" "$APPS_RECORD")
}
# apps_toolbars_are_stock RC FILE: the user never edited those that Lunaria sets
apps_toolbars_are_stock() {
  local line current
  while IFS= read -r line; do
    current="$(apps_get_toolbar "$2" "${line%%:*}")"
    [ -z "$current" ] || grep -qxF "$1 $current" "$HERE/apps/default-toolbars.txt" || return 1
  done < <(apps_list_toolbars "$HERE/apps/kxmlgui5/$1")
}

apps_install_toolbars() {
  local rc file ours kept="" TMP_RC="$TMP/app.rc"
  touch "$APPS_RECORD"
  for ours in "$HERE"/apps/kxmlgui5/*/*.rc; do
    rc="${ours#"$HERE/apps/kxmlgui5/"}"; file="$DATA/kxmlgui5/$rc"
    if grep -qF "rc|$rc|" "$APPS_RECORD"; then
      # changed since by the user, who may also have gone back to KDE's layout
      if ! apps_toolbars_are_ours "$rc" "$file"; then kept+=" ${rc%%/*}"; continue; fi
    elif ! apps_toolbars_are_stock "$rc" "$file"; then
      kept+=" ${rc%%/*}"; continue
    elif [ "$rc" = konsole/konsoleui.rc ]; then
      apps_forget_konsole_toolbars
    fi
    apps_write_rc "$rc" yes
    sed -i "\#^rc|$rc|#d" "$APPS_RECORD"
    apps_list_toolbars "$ours" | sed "s#^#rc|$rc|#" >> "$APPS_RECORD"
  done
  if [ -n "$kept" ]; then say "Your own toolbars are kept:$(printf '%s\n' $kept | sort -u | tr '\n' ' ' | sed 's/^/ /; s/ $//')"; fi
}

# Konsole remembers which toolbars are visible, and that wins over the layout
apps_forget_konsole_toolbars() {
  k --file "${XDG_STATE_HOME:-$HOME/.local/state}/konsolestaterc" --group MainWindow --key State --delete
  k --file konsolerc --group MainWindow --key State --delete
}

# ------------------------------------------------------------ settings
apps_install_settings() {
  local file group key default value current line old new
  touch "$APPS_RECORD"
  while IFS='|' read -r file group key default value; do
    case "$file" in ''|'#'*) continue ;; esac
    file="${file/#@data/$DATA}"
    current="$(kread --file "$file" --group "$group" --key "$key")"
    line="$(grep -F "key|$file|$group|$key|" "$APPS_RECORD" || true)"
    if [ -n "$line" ]; then
      IFS='|' read -r _ _ _ _ old new <<< "$line"
      [ "$current" = "$new" ] || continue   # changed since by the user
    elif [ -z "$current" ] || [ "$current" = "$default" ]; then
      old="$current"
    else
      continue
    fi
    k --file "$file" --group "$group" --key "$key" "$value"
    grep -vF "key|$file|$group|$key|" "$APPS_RECORD" > "$TMP/app-layouts" || true
    printf 'key|%s|%s|%s|%s|%s\n' "$file" "$group" "$key" "$old" "$value" >> "$TMP/app-layouts"
    cat "$TMP/app-layouts" > "$APPS_RECORD"
  done < "$HERE/apps/settings.conf"
}

# ------------------------------------------------------------ undo
# Back to the user's layouts. What they changed after the installation stays.
apps_undo_layouts() {
  local rc file group key old new TMP_RC
  [ -f "$APPS_RECORD" ] || return 0
  TMP_RC="$(mktemp)"
  while IFS= read -r rc; do
    [ -f "$HERE/apps/kxmlgui5/$rc" ] || continue
    if apps_toolbars_are_ours "$rc" "$DATA/kxmlgui5/$rc"; then
      apps_write_rc "$rc" no
      if [ "$rc" = konsole/konsoleui.rc ]; then apps_forget_konsole_toolbars; fi
    fi
  done < <(sed -n 's#^rc|\([^|]*\)|.*#\1#p' "$APPS_RECORD" | sort -u)
  while IFS='|' read -r _ file group key old new; do
    [ "$(kread --file "$file" --group "$group" --key "$key")" = "$new" ] || continue
    if [ -n "$old" ]; then k --file "$file" --group "$group" --key "$key" "$old"
    else k --file "$file" --group "$group" --key "$key" --delete; fi
  done < <(grep '^key|' "$APPS_RECORD")
  rm -f "$APPS_RECORD" "$TMP_RC"
}

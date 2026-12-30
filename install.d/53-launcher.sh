# shellcheck shell=bash
# Launcher and search: Index on Meta alone, KRunner on Alt+Space.
config_files krunnerrc kglobalshortcutsrc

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

# Lunaria 1.5 took Alt+Space from KRunner in this file
restore_krunner_shortcut() {
  local tab=$'\t'
  if [ "$(kread --file kglobalshortcutsrc --group services --group org.kde.krunner.desktop --key _launch)" = "Alt+F2${tab}Search" ]; then
    k --file kglobalshortcutsrc --group services --group org.kde.krunner.desktop --key _launch --delete
  fi
}

launcher_apply() {
  # KRunner: a floating search box in the middle of the screen
  k --file krunnerrc --group General --key FreeFloating true

  # Meta alone opens the Index launcher (Plasma's "Activate Application
  # Launcher"), Alt+Space opens KRunner, and nothing else listens to either key.
  # Lunaria 1.5 gave Alt+Space to the launcher widget and Meta to the Overview:
  # undo that in the files, then live through kglobalaccel, which keeps its
  # shortcuts in memory and would write the old ones back.
  say "Shortcuts: Meta opens the launcher, Alt+Space opens KRunner…"
  restore_krunner_shortcut
  if [ "$(kread --file kwinrc --group ModifierOnlyShortcuts --key Meta)" = \
       "org.kde.kglobalaccel,/component/kwin,org.kde.kglobalaccel.Component,invokeShortcut,Overview" ]; then
    k --file kwinrc --group ModifierOnlyShortcuts --key Meta --delete
  fi
  # no widget shortcut on the launcher (kept layouts may still have Alt+Space)
  plasma_script 'panels().forEach(function (p) { p.widgets("org.lunaria.index").forEach(function (w) { w.globalShortcut = ""; }); });' || true
  if have busctl && gaccel allComponents >/dev/null; then
    gaccel_free "$KEY_ALT_SPACE" org.kde.krunner.desktop _launch
    gaccel_free "$KEY_META" plasmashell "activate application launcher"
    gaccel_set org.kde.krunner.desktop _launch "$KEY_ALT_SPACE" "$KEY_ALT_F2" "$KEY_SEARCH"
    gaccel_set plasmashell "activate application launcher" "$KEY_META" "$KEY_ALT_F1"
  fi
}

launcher_remove() {
  # KRunner back to its default place, unless the backup had its own setting
  in_backup krunnerrc || k --file krunnerrc --group General --key FreeFloating --delete
  restore_krunner_shortcut
}

# shellcheck shell=bash
# Shared by install.sh and uninstall.sh. The theme itself lives in the modules
# next to this file: read install.d/README.md before adding one.

DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
CONF="${XDG_CONFIG_HOME:-$HOME/.config}"

say()  { printf '\033[1;34m◐\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!\033[0m %s\n' "$*" >&2; }
have() { command -v "$1" >/dev/null 2>&1; }
has_lib() { find /usr/lib /usr/lib64 -path "*$1*" -print -quit 2>/dev/null | grep -q .; }
has_font() { fc-list : family 2>/dev/null | grep -i -- "$1" >/dev/null; }
k() { kwriteconfig6 "$@"; }
kread() { kreadconfig6 "$@" 2>/dev/null || true; }

QDBUS=""
for q in qdbus6 qdbus-qt6 qdbus; do have "$q" && { QDBUS="$q"; break; }; done

# ------------------------------------------------------------ registration
# Called by the modules while they are loaded, before anything runs.
declare -A PKGS=()          # package manager -> packages
CONFIG_FILES=()             # files and folders of ~/.config to back up
FLAGS=()                    # "option|variable|value|help"
OPTIONS=()                  # "option|variable|placeholder|help"
REMEMBERED=()               # variables kept from one installation to the next
declare -A DEFAULTS=()      # their values before any option

packages() { local pm="$1"; shift; PKGS[$pm]="${PKGS[$pm]:-} $*"; }
config_files() { CONFIG_FILES+=("$@"); }
# add_flag --no-thing VARIABLE VALUE "help": the option sets VARIABLE to VALUE
add_flag() { FLAGS+=("$1|$2|$3|$4"); }
# add_option --thing VARIABLE DEFAULT PLACEHOLDER "help": the option takes a value
add_option() { printf -v "$2" '%s' "$3"; OPTIONS+=("$1|$2|$4|$5"); }
# remember VARIABLE...: an update keeps the value (0 or 1) chosen for these. Each
# of their options also gets its opposite: --no-gtk and --gtk, --union and --no-union
remember() { REMEMBERED+=("$@"); }

# parse_option ARG [NEXT]: 1 = unknown; OPTION_SHIFT = arguments used
parse_option() {
  local entry opt var value
  for entry in "${FLAGS[@]}"; do
    IFS='|' read -r opt var value _ <<< "$entry"
    if [ "$1" = "$opt" ]; then printf -v "$var" '%s' "$value"; OPTION_SHIFT=1; return 0; fi
  done
  for entry in "${FLAGS[@]}"; do
    IFS='|' read -r opt var _ _ <<< "$entry"
    case "$opt" in --no-*) opt="--${opt#--no-}" ;; *) opt="--no-${opt#--}" ;; esac
    if [ "$1" = "$opt" ] && [ -n "${DEFAULTS[$var]:-}" ]; then
      printf -v "$var" '%s' "${DEFAULTS[$var]}"; OPTION_SHIFT=1; return 0
    fi
  done
  for entry in "${OPTIONS[@]}"; do
    IFS='|' read -r opt var value _ <<< "$entry"
    case "$1" in
      "$opt") [ -n "${2:-}" ] || { echo "$opt needs a value: $value" >&2; exit 1; }
              printf -v "$var" '%s' "$2"; OPTION_SHIFT=2; return 0 ;;
      "$opt="*) printf -v "$var" '%s' "${1#"$opt="}"; OPTION_SHIFT=1; return 0 ;;
    esac
  done
  return 1
}
print_options() {
  local entry opt value help
  for entry in "${FLAGS[@]}"; do
    IFS='|' read -r opt _ _ help <<< "$entry"; printf '  %-18s %s\n' "$opt" "$help"
  done
  for entry in "${OPTIONS[@]}"; do
    IFS='|' read -r opt _ value help <<< "$entry"; printf '  %-18s %s\n' "$opt $value" "$help"
  done
}

# ------------------------------------------------------------ modules
MODULES=()                  # function prefixes, in the order of the file names
load_modules() {
  local f name
  for f in "$HERE"/install.d/[0-9][0-9]-*.sh; do
    name="${f##*/}"; name="${name#??-}"; name="${name%.sh}"
    # shellcheck disable=SC1090
    . "$f"
    MODULES+=("${name//-/_}")
  done
  for name in "${REMEMBERED[@]}"; do DEFAULTS[$name]="${!name}"; done
}

# ------------------------------------------------------------ choices
# What the user chose is kept in ~/.config/lunariarc: [Install] has the options
# of install.sh, [Look] what settings/lunaria-settings.sh changes.
LUNARIA_RC=lunariarc
recall_options() {
  local var value
  for var in "${REMEMBERED[@]}"; do
    value="$(kread --file "$LUNARIA_RC" --group Install --key "$var")"
    case "$value" in 0|1) printf -v "$var" '%s' "$value" ;; esac
  done
}
# kept_options: the options that give the remembered choices, on one line
kept_options() {
  local entry opt var value out=""
  for entry in "${FLAGS[@]}"; do
    IFS='|' read -r opt var value _ <<< "$entry"
    if [ -n "${DEFAULTS[$var]:-}" ] && [ "${!var}" = "$value" ]; then out="$out $opt"; fi
  done
  printf '%s' "${out# }"
}
# save_options: before a module turns one off because this computer lacks something
save_options() {
  local var
  for var in "${REMEMBERED[@]}"; do
    if [ "${!var}" = "${DEFAULTS[$var]}" ]; then k --file "$LUNARIA_RC" --group Install --key "$var" --delete
    else k --file "$LUNARIA_RC" --group Install --key "$var" "${!var}"; fi
  done
}
# run_hook HOOK: calls <module>_HOOK for every module that defines it
run_hook() {
  local m
  for m in "${MODULES[@]}"; do
    if declare -F "${m}_$1" >/dev/null; then "${m}_$1"; fi
  done
}
run_hook_reversed() {
  local i m
  for ((i = ${#MODULES[@]} - 1; i >= 0; i--)); do
    m="${MODULES[$i]}"
    if declare -F "${m}_$1" >/dev/null; then "${m}_$1"; fi
  done
}

# ------------------------------------------------------------ helpers
# by_variant LIGHT DARK: prints the value for the version being installed
by_variant() { if [ "$VARIANT" = dark ]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }

can_download() { [ "$DOWNLOAD" = 1 ] && have curl; }

copy_dirs() { # copy_dirs <source dir> <destination dir>: replaces each folder
  local d n
  mkdir -p "$2"
  for d in "$1"/*/; do
    n="$(basename "$d")"
    rm -rf "${2:?}/$n"; cp -R "$d" "$2/$n"
  done
}

# plasma_script JAVASCRIPT: runs it in the running desktop (fails without one)
plasma_script() {
  [ -n "$QDBUS" ] && "$QDBUS" org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$1" >/dev/null 2>&1
}

shell_running() { pgrep -u "$(id -u)" -x plasmashell >/dev/null; }
# stop_shell: returns once plasmashell is gone. It writes its settings while it
# quits: a file changed before that would be overwritten.
stop_shell() {
  if have kquitapp6; then kquitapp6 plasmashell >/dev/null 2>&1 || true; else pkill -u "$(id -u)" -x plasmashell || true; fi
  for _ in $(seq 20); do shell_running || break; sleep 0.5; done
}
restart_shell() {
  stop_shell
  if have kstart; then kstart plasmashell >/dev/null 2>&1 || true; else (setsid plasmashell >/dev/null 2>&1 &); fi
  for _ in $(seq 40); do
    busctl --user status org.kde.plasmashell >/dev/null 2>&1 && break
    qdbus6 org.kde.plasmashell /PlasmaShell >/dev/null 2>&1 && break
    sleep 0.5
  done
  sleep 2
}

# first non-empty "launchers=" of a task manager in the panel configuration
read_launchers() {
  awk -F= '/^\[/{sec=$0} /^launchers=/ && sec ~ /\[Configuration\]\[General\]/ && $2 != "" {sub(/^launchers=/, ""); print; exit}' \
    "$CONF/plasma-org.kde.plasma.desktop-appletsrc" 2>/dev/null || true
}

# in_backup FILE: the user's backup (restored by uninstall.sh) has this file
in_backup() { [ -n "${BACKUP:-}" ] && [ -e "$BACKUP/$1" ]; }

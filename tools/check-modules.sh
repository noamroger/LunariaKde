#!/usr/bin/env bash
# Checks the installer modules (CI): each one has a _remove function and only
# hooks that exist, no two of them share an option, and no function ends with
# "test && command", which stops the installation when the test is false.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../install.d/lib.sh
. "$HERE/install.d/lib.sh"
load_modules
bad=0
error() { echo "::error::$*"; bad=1; }
for f in "$HERE"/install.d/[0-9][0-9]-*.sh; do
  name="${f##*/}"; m="${name#??-}"; m="${m%.sh}"; m="${m//-/_}"
  declare -F "${m}_remove" >/dev/null || error "$name: ${m}_remove is missing"
  for fn in $(grep -oE "^${m}_[a-z]+\(\)" "$f" | tr -d '()'); do
    case "$fn" in *_recall|*_fetch|*_files|*_apply|*_finish|*_remove) ;; *) error "$name: $fn is not a hook" ;; esac
  done
  last="$(awk '/^}/ { print prev } { prev = $0 }' "$f" | grep -E '^  (\[|\[\[|test|have|has_).* && ' | grep -vE '\|\| ' || true)"
  [ -z "$last" ] || error "$name: a function ends with a test: $last"
done
dup="$(printf '%s\n' "${FLAGS[@]}" "${OPTIONS[@]}" | cut -d'|' -f1 | sort | uniq -d)"
[ -z "$dup" ] || error "option declared twice: $dup"
dup="$(printf '%s\n' "${MODULES[@]}" | sort | uniq -d)"
[ -z "$dup" ] || error "module name used twice: $dup"
[ "$bad" = 1 ] || echo "ok: ${#MODULES[@]} modules"
exit "$bad"

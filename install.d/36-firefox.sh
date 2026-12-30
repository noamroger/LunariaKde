# shellcheck shell=bash
# Firefox theme, only with --firefox: Firefox style sheets are not a stable
# interface, an update of Firefox can break part of the look.
FIREFOX_THEME=0
add_flag --firefox FIREFOX_THEME 1 "also theme Firefox (all its profiles)"
remember FIREFOX_THEME

FIREFOX_PREF='user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true); // Lunaria'

firefox_profile_dirs() { # one profile folder per line
  local root
  for root in "$HOME/.mozilla/firefox" "$CONF/mozilla/firefox" \
              "$HOME/.var/app/org.mozilla.firefox/.mozilla/firefox" \
              "$HOME/.var/app/org.mozilla.firefox/config/mozilla/firefox" \
              "$HOME/snap/firefox/common/.mozilla/firefox"; do
    if [ -d "$root" ]; then find "$root" -mindepth 2 -maxdepth 2 \( -name prefs.js -o -name times.json \) -printf '%h\n'; fi
  done | sort -u
}

# drop_line LINE FILE: removes the line, and the file if nothing is left
firefox_drop_line() {
  local rest
  [ -f "$2" ] || return 0
  rest="$(grep -vxF -- "$1" "$2" || true)"
  if [ -n "$rest" ]; then printf '%s\n' "$rest" > "$2"; else rm -f "$2"; fi
}

# installed by a version that did not remember --firefox
firefox_recall() {
  local profile
  while IFS= read -r profile; do
    if [ -d "$profile/chrome/lunaria" ]; then FIREFOX_THEME=1; fi
  done < <(firefox_profile_dirs)
}

firefox_files() {
  local profile file line found=0
  if [ "$FIREFOX_THEME" = 0 ]; then firefox_remove; return 0; fi
  while IFS= read -r profile; do
    found=1
    mkdir -p "$profile/chrome"
    rm -rf "$profile/chrome/lunaria"; cp -R "$HERE/firefox" "$profile/chrome/lunaria"
    for file in userChrome userContent; do
      line="@import url(\"lunaria/$file.css\");"
      firefox_drop_line "$line" "$profile/chrome/$file.css"
      # an @import only counts before the other rules
      if [ -f "$profile/chrome/$file.css" ]; then
        printf '%s\n%s\n' "$line" "$(cat "$profile/chrome/$file.css")" > "$profile/chrome/$file.css"
      else
        printf '%s\n' "$line" > "$profile/chrome/$file.css"
      fi
    done
    firefox_drop_line "$FIREFOX_PREF" "$profile/user.js"
    printf '%s\n' "$FIREFOX_PREF" >> "$profile/user.js"
  done < <(firefox_profile_dirs)
  if [ "$found" = 1 ]; then say "Firefox theme installed: restart Firefox to see it."
  else warn "No Firefox profile found: start Firefox once, then run install.sh --firefox again."; fi
}

firefox_remove() {
  local profile file
  while IFS= read -r profile; do
    [ -d "$profile/chrome/lunaria" ] || continue
    rm -rf "$profile/chrome/lunaria"
    for file in userChrome userContent; do
      firefox_drop_line "@import url(\"lunaria/$file.css\");" "$profile/chrome/$file.css"
    done
    rmdir "$profile/chrome" 2>/dev/null || true
    firefox_drop_line "$FIREFOX_PREF" "$profile/user.js"
  done < <(firefox_profile_dirs)
}

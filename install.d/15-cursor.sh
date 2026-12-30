# shellcheck shell=bash
# Mouse cursor: Bibata Modern Ice, a rounded white arrow with a black outline.
CURSOR=breeze_cursors
config_files kcminputrc

cursor_fetch() {
  can_download || return 0
  if [ -d "$DATA/icons/Bibata-Modern-Ice" ]; then
    CURSOR=Bibata-Modern-Ice
    return 0
  fi
  say "Bibata Modern Ice cursor…"
  if curl -fsSL https://github.com/ful1e5/Bibata_Cursor/releases/latest/download/Bibata-Modern-Ice.tar.xz -o "$TMP/bibata.tar.xz" \
     && mkdir -p "$DATA/icons" && tar -xJf "$TMP/bibata.tar.xz" -C "$DATA/icons"; then
    CURSOR=Bibata-Modern-Ice
  else
    warn "Cursor not downloaded: using Breeze."
  fi
}

cursor_apply() {
  if have plasma-apply-cursortheme; then plasma-apply-cursortheme "$CURSOR" >/dev/null 2>&1 || true; fi
}

cursor_remove() {
  # the cursor stays installed (other themes can use it). To remove it too:
  #   rm -rf ~/.local/share/icons/Bibata-Modern-Ice
  :
}

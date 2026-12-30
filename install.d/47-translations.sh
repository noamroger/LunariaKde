# shellcheck shell=bash
# Translations of Lunaria's texts (translations/, written by
# tools/translations.py). Every KDE program looks in ~/.local/share/locale: the
# widgets under their own name, the rest under "lunaria".

translations_files() {
  local dir to name
  translations_remove
  for dir in "$HERE"/translations/locale/*/LC_MESSAGES; do
    to="$DATA/locale/${dir#"$HERE/translations/locale/"}"
    mkdir -p "$to"
    # a new file, never written over the old one: running programs have it open
    cp "$dir/lunaria.mo" "$to/lunaria.mo"
    for name in "$HERE"/plasmoids/*/ "$HERE"/settings/org.lunaria.*/; do
      ln -s lunaria.mo "$to/plasma_applet_$(basename "$name").mo"
    done
  done
}

translations_remove() {
  rm -f "$DATA"/locale/*/LC_MESSAGES/lunaria.mo "$DATA"/locale/*/LC_MESSAGES/plasma_applet_org.lunaria.*.mo
  # the folders that are left empty
  rmdir "$DATA"/locale/*/LC_MESSAGES "$DATA"/locale/*/ "$DATA/locale" 2>/dev/null || true
}

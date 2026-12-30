# shellcheck shell=bash
# Settings of single apps. Konsole: dark see-through glass, as in LunariaOS.
config_files konsolerc

apps_files() {
  mkdir -p "$DATA/konsole"
  cp -f "$HERE"/konsole/Lunaria.profile "$HERE"/konsole/Lunaria.colorscheme "$DATA/konsole/"
}

apps_apply() {
  k --file konsolerc --group "Desktop Entry" --key DefaultProfile Lunaria.profile
}

apps_remove() {
  # back to the default profile, unless the backup had its own
  if [ "$(kread --file konsolerc --group "Desktop Entry" --key DefaultProfile)" = Lunaria.profile ]; then
    k --file konsolerc --group "Desktop Entry" --key DefaultProfile --delete
  fi
  rm -f "$DATA/konsole/Lunaria.profile" "$DATA/konsole/Lunaria.colorscheme"
}

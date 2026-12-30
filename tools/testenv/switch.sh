#!/bin/bash
# In the container: applies the other global theme, then the first one again,
# and checks each time that the settings are those of an installed Lunaria.
bad=0
check() { # check EXPECTED FILE GROUP KEY
  local got; got="$(kreadconfig6 --file "$2" --group "$3" --key "$4")"
  [ "$got" = "$1" ] || { echo "  BAD $2 [$3] $4=$got, expected $1"; bad=$((bad + 1)); }
}
apply() { # apply light|dark
  local package=org.lunaria.desktop scheme=LunariaLight style=kvantum icons=Lunaria frame=Lunaria
  if [ "$1" = dark ]; then
    package=org.lunaria.desktop.dark scheme=LunariaDark style=kvantum-dark icons=Lunaria-Dark frame=LunariaDark
  fi
  echo "$1"; plasma-apply-lookandfeel -a "$package"; sleep 3
  check $package kdeglobals KDE LookAndFeelPackage
  check $scheme kdeglobals General ColorScheme
  check $style kdeglobals KDE widgetStyle
  check $icons kdeglobals Icons Theme
  check lunaria plasmarc Theme name
  check __aurorae__svg__$frame kwinrc org.kde.kdecoration2 theme
  check VeryLarge kwinrc org.kde.kdecoration2 BorderSize
  check IAX kwinrc org.kde.kdecoration2 ButtonsOnRight
  check $package ksplashrc KSplash Theme
  check KvLunaria Kvantum/kvantum.kvconfig General theme
  # "kvantum-dark" looks for these names
  for f in KvLunaria KvLunariaFiles KvLunariaKirigami; do
    [ -f ~/.config/Kvantum/${f}Dark/${f}Dark.kvconfig ] || { echo "  BAD no ${f}Dark"; bad=$((bad + 1)); }
  done
}
if [ "$(kreadconfig6 --file kdeglobals --group General --key ColorScheme)" = LunariaDark ]; then
  apply light; apply dark
else
  apply dark; apply light
fi
echo "$bad bad settings"; [ $bad = 0 ]

# Lunaria look for the results of KRunner (sourced by Plasma at login, from
# ~/.config/plasma-workspace/env/).
#
# KRunner has no theme, but it draws its results with the QML module
# org.kde.milou. This makes a copy of that module in ~/.local/share/
# lunaria-krunner/qml with the files of ~/.local/share/lunaria-krunner/milou,
# and KRunner alone is told to look there first (see 53-launcher.sh). It is
# rebuilt at every login to follow Plasma updates. When the module does not look
# as expected there is no copy, and KRunner keeps its own look.
# It runs in a subshell: nothing here can stop the session from starting.
(
  ours="${XDG_DATA_HOME:-$HOME/.local/share}/lunaria-krunner"
  dst="$ours/qml/org/kde/milou"
  rm -rf "$ours/qml"
  [ -f "$ours/milou/ResultDelegate.qml" ] || exit 0

  src=""
  for d in "$(qtpaths6 --query QT_INSTALL_QML 2>/dev/null)" "$(qmake6 -query QT_INSTALL_QML 2>/dev/null)" \
           /usr/lib/qt6/qml /usr/lib64/qt6/qml /usr/lib/*/qt6/qml; do
    if [ -n "$d" ] && [ -f "$d/org/kde/milou/qmldir" ]; then src="$d/org/kde/milou"; break; fi
  done
  [ -n "$src" ] || exit 0
  # what the files rely on
  grep -q 'ResultDelegate {' "$src/ResultsView.qml" && grep -q '^ *id: listView$' "$src/ResultsView.qml" \
    && grep -q 'function activateNextAction' "$src/ResultDelegate.qml" || exit 0

  mkdir -p "$dst" || exit 0
  # everything as in the stock module, except that "prefer" would send Qt back
  # to the files compiled into it
  for f in "$src"/*; do ln -s "$f" "$dst/"; done
  rm -f "$dst/qmldir" "$dst/ResultsView.qml" "$dst/ResultDelegate.qml"
  grep -v '^prefer ' "$src/qmldir" > "$dst/qmldir"
  sed 's|^ *id: listView$|&\n    LunariaSearchBar { results: listView }|' "$src/ResultsView.qml" > "$dst/ResultsView.qml"
  cp -R "$ours/milou/lunaria" "$ours/milou/LunariaSearchBar.qml" "$dst/"
  if grep -q 'required property var actions' "$src/ResultDelegate.qml"; then old='6\.0-6\.5'; else old='6\.6+'; fi
  sed "/\/\/ $old\$/d" "$ours/milou/ResultDelegate.qml" > "$dst/ResultDelegate.qml"
) || true

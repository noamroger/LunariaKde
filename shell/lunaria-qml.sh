# Lunaria's own versions of Plasma QML modules (sourced by Plasma at login, from
# ~/.config/plasma-workspace/env/): the volume and brightness pill.
lunaria_qml="${XDG_DATA_HOME:-$HOME/.local/share}/lunaria-qml"
if [ -d "$lunaria_qml" ]; then
  case ":${QML_IMPORT_PATH:-}:" in
    *":$lunaria_qml:"*) ;;
    *) export QML_IMPORT_PATH="$lunaria_qml${QML_IMPORT_PATH:+:$QML_IMPORT_PATH}" ;;
  esac
fi
unset lunaria_qml

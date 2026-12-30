// Lunaria Settings: every choice of the theme in one window, without a
// terminal. It is a Plasma applet that "plasmawindowed" opens as an app, so
// it needs nothing that Plasma does not already bring. What it changes goes
// through settings/lunaria-settings.sh (Backend.qml).
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root
    Plasmoid.title: i18n("Lunaria Settings")
    Plasmoid.icon: "lunaria-settings"
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    fullRepresentation: SettingsWindow {
        Layout.minimumWidth: Kirigami.Units.gridUnit * 48
        Layout.minimumHeight: Kirigami.Units.gridUnit * 34
        Layout.preferredWidth: Kirigami.Units.gridUnit * 48
        Layout.preferredHeight: Kirigami.Units.gridUnit * 34
    }
}

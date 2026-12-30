/*
 * Lunaria Index: the LunariaOS launcher for Plasma 6.
 * - In the taskbar: the Lunaria logo. A click, or the Meta key (Plasma's
 *   "Activate Application Launcher"), opens the full launcher ("Search
 *   anything", category pills, favorites, recent apps, app grid, user bar).
 * - Alt+Space is left to KRunner.
 */
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import "lunaria"

PlasmoidItem {
    id: root

    Plasmoid.icon: Plasmoid.configuration.icon || "lunaria-start"
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    switchWidth: Kirigami.Units.gridUnit * 10
    switchHeight: Kirigami.Units.gridUnit * 10
    preferredRepresentation: compactRepresentation

    readonly property alias library: library
    // Plasma's app models look here for "hiddenApplications", and offer "Hide
    // Application" when they find it
    readonly property QtObject configuration: Plasmoid.configuration

    // Apps, categories, favorites: kept ready between two openings
    Library {
        id: library
        plasmoidItem: root
    }

    compactRepresentation: MouseArea {
        id: compact
        hoverEnabled: true
        Layout.minimumWidth: Math.max(Kirigami.Units.iconSizes.small, height)
        Layout.preferredWidth: height
        onClicked: root.expanded = !root.expanded

        Kirigami.Icon {
            anchors.centerIn: parent
            width: Math.round(Math.min(parent.width, parent.height) * 0.72)
            height: width
            source: Plasmoid.icon
            active: compact.containsMouse || root.expanded
            scale: compact.pressed ? 0.9 : 1
            Behavior on scale { NumberAnimation { duration: Theme.durationPress; easing.type: Easing.OutCubic } }
        }
    }

    fullRepresentation: IndexView {
        id: popupView
        Layout.preferredWidth: implicitWidth
        Layout.preferredHeight: implicitHeight
        Layout.minimumWidth: implicitWidth
        Layout.minimumHeight: implicitHeight
        library: root.library
        plasmoidItem: root
        onCloseRequested: root.expanded = false
        Connections {
            target: root
            function onExpandedChanged() {
                if (root.expanded) {
                    popupView.reset();
                }
            }
        }
    }
}

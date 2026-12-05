/*
 * Lunaria Index: the LunariaOS launcher for Plasma 6.
 * - In the taskbar: the Lunaria logo. A click, or the Meta key (Plasma's
 *   "Activate Application Launcher"), opens the full launcher ("Search
 *   anything", category pills, app grid, user bar).
 * - Alt+Space is left to KRunner.
 */
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.kicker as Kicker

PlasmoidItem {
    id: root

    Plasmoid.icon: Plasmoid.configuration.icon || "lunaria-start"
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    switchWidth: Kirigami.Units.gridUnit * 10
    switchHeight: Kirigami.Units.gridUnit * 10
    preferredRepresentation: compactRepresentation

    // Categories and apps for the popup
    Kicker.RootModel {
        id: rootModel
        appletInterface: root
        flat: false
        sorted: true
        showSeparators: false
        showTopLevelItems: false
        showAllApps: true
        showAllAppsCategorized: false
        showRecentApps: false
        showRecentDocs: false
        showPowerSession: false
        showFavoritesPlaceholder: false
        appNameFormat: 0
        Component.onCompleted: refresh()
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
            Behavior on scale { NumberAnimation { duration: Kirigami.Units.shortDuration } }
        }
    }

    fullRepresentation: IndexView {
        id: popupView
        Layout.preferredWidth: implicitWidth
        Layout.preferredHeight: implicitHeight
        Layout.minimumWidth: implicitWidth
        Layout.minimumHeight: implicitHeight
        appsModel: rootModel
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

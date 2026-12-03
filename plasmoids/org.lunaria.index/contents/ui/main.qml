/*
 * Lunaria Index: the LunariaOS launcher for Plasma 6.
 * - In the taskbar: the Lunaria logo. A click opens the full launcher
 *   ("Search anything", category pills, app grid, user bar).
 * - Global shortcut (Alt+Space by default): "Index Search", a small search
 *   box in the middle of the screen; "View all apps" grows it into the grid.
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
    // the shortcut opens Index Search instead of the panel popup
    activationTogglesExpanded: false

    // Categories and apps, shared by the popup and Index Search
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

    function toggleSearch() {
        if (root.expanded) {
            root.expanded = false;
        }
        searchWindow.toggle();
    }

    Connections {
        target: Plasmoid
        function onActivated() { root.toggleSearch(); }
    }

    compactRepresentation: MouseArea {
        id: compact
        hoverEnabled: true
        Layout.minimumWidth: Kirigami.Units.iconSizes.small
        Layout.preferredWidth: height
        onClicked: {
            searchWindow.close();
            root.expanded = !root.expanded;
        }

        Kirigami.Icon {
            anchors.fill: parent
            anchors.margins: Math.round(parent.height * 0.12)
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

    SearchWindow {
        id: searchWindow
        appsModel: rootModel
        plasmoidItem: root
    }
}

// Lunaria Separator: the short light line after the logo in the LunariaOS
// taskbar (about a third of the bar's height, rounded ends). Next to the task
// manager, it also arranges the previews of the windows (WindowPreviews.qml).
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root
    readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    fullRepresentation: Item {
        readonly property real gap: Kirigami.Units.smallSpacing * 2
        Layout.minimumWidth: root.vertical ? -1 : gap * 2 + 2
        Layout.maximumWidth: root.vertical ? -1 : gap * 2 + 2
        Layout.minimumHeight: root.vertical ? gap * 2 + 2 : -1
        Layout.maximumHeight: root.vertical ? gap * 2 + 2 : -1
        Layout.fillHeight: !root.vertical
        Layout.fillWidth: root.vertical
        Rectangle {
            anchors.centerIn: parent
            width: root.vertical ? Math.round(parent.width * 0.4) : 2
            height: root.vertical ? 2 : Math.round(parent.height * 0.4)
            radius: 1
            color: Qt.rgba(1, 1, 1, 0.85)
        }
        // in a loader: the line stays if a Plasma update breaks it
        Loader { source: "WindowPreviews.qml" }
    }
}

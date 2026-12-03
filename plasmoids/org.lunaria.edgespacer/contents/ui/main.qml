// Lunaria Edge Spacer.
// When a floating panel touches a window it grows by its floating margin on
// every side, but Plasma keeps the widgets where they were: the first and
// last items then look off-centre in the bar's rounded ends. This spacer is
// as wide as the floating margin while the panel floats and shrinks to zero
// when it docks, so the items keep the same distance from the bar's edge.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root
    // Panel.qml uses 8 px when the Plasma style has no "floating" frame
    readonly property real floatingMargin: 8
    readonly property bool floating: (Plasmoid.containmentDisplayHints
        & PlasmaCore.Types.ContainmentPrefersFloatingApplets) !== 0
    property real size: floating ? floatingMargin : 0
    Behavior on size { NumberAnimation { duration: Kirigami.Units.longDuration; easing.type: Easing.OutCubic } }

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    fullRepresentation: Item {
        Layout.minimumWidth: root.size
        Layout.preferredWidth: root.size
        Layout.maximumWidth: root.size
        Layout.fillHeight: true
    }
}

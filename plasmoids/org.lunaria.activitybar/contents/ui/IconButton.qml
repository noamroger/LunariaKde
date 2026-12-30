// Round glass button with a theme icon, for the control center.
import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import "lunaria"

Rectangle {
    id: button
    property string icon
    property string label            // tooltip and screen readers
    property bool checked: false
    property bool flat: false        // no fill until the pointer is over it
    property real iconSize: Math.round(width * 0.5)
    property bool interactive: true  // false: a plain icon, not greyed out
    signal clicked()

    implicitWidth: Kirigami.Units.gridUnit * 1.9
    implicitHeight: implicitWidth
    radius: height / 2
    color: checked ? (area.containsMouse ? Theme.accentHover : Theme.accent)
        : Qt.rgba(1, 1, 1, area.containsMouse ? 0.2 : flat ? 0 : 0.1)
    border.width: activeFocus ? 2 : 0
    border.color: Theme.accentHover
    opacity: enabled ? 1 : 0.4
    activeFocusOnTab: interactive
    scale: area.pressed ? 0.9 : 1
    Behavior on color { ColorAnimation { duration: Theme.durationHover } }
    Behavior on scale { NumberAnimation { duration: Theme.durationPress; easing.type: Easing.OutCubic } }

    Accessible.role: interactive ? Accessible.Button : Accessible.Graphic
    Accessible.name: label
    Accessible.onPressAction: clicked()
    Keys.onSpacePressed: clicked()
    Keys.onReturnPressed: clicked()

    Kirigami.Icon {
        anchors.centerIn: parent
        width: button.iconSize; height: width
        source: button.icon
        color: Theme.glassText
        isMask: true
    }
    MouseArea {
        id: area
        anchors.fill: parent
        enabled: button.interactive
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
    PlasmaComponents.ToolTip {
        text: button.label
        visible: area.containsMouse && button.label !== ""
    }
}

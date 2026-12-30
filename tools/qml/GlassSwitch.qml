// On/off switch on glass. "toggled" is emitted when the user flips it; the
// owner writes the state back (checked: ..., onToggled: ...).
import QtQuick

Rectangle {
    id: control
    property bool checked: false
    property string label: ""       // read by screen readers
    signal toggled()

    implicitWidth: 44
    implicitHeight: 26
    radius: height / 2
    color: checked ? Theme.accent : Qt.rgba(1, 1, 1, area.containsMouse ? 0.24 : 0.16)
    border.width: activeFocus ? 2 : 0
    border.color: Theme.accentHover
    opacity: enabled ? 1 : 0.4
    activeFocusOnTab: true
    Behavior on color { ColorAnimation { duration: Theme.durationHover } }

    Accessible.role: Accessible.CheckBox
    Accessible.name: label
    Accessible.checkable: true
    Accessible.checked: checked
    Accessible.onPressAction: toggled()
    Accessible.onToggleAction: toggled()
    Keys.onSpacePressed: toggled()
    Keys.onReturnPressed: toggled()

    Rectangle {
        readonly property real gap: 3
        x: control.checked ? control.width - width - gap : gap
        anchors.verticalCenter: parent.verticalCenter
        height: control.height - 2 * gap
        width: height
        radius: height / 2
        color: Theme.glassText
        Behavior on x { NumberAnimation { duration: Theme.durationHover; easing.type: Easing.OutCubic } }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: control.toggled()
    }
}

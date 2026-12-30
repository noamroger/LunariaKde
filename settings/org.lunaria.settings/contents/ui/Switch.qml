// On/off switch on a card (GlassSwitch is made for dark glass).
import QtQuick
import "lunaria"

Rectangle {
    id: control
    required property var look
    property bool checked: false
    property string label: ""
    signal toggled(bool on)
    function flip() { toggled(!checked); }

    implicitWidth: 44
    implicitHeight: 26
    radius: height / 2
    color: checked ? look.accent : Qt.rgba(look.text.r, look.text.g, look.text.b, area.containsMouse ? 0.24 : 0.18)
    opacity: enabled ? 1 : 0.4
    activeFocusOnTab: true
    Behavior on color { ColorAnimation { duration: Theme.durationHover } }

    Accessible.role: Accessible.CheckBox
    Accessible.name: label
    Accessible.checkable: true
    Accessible.checked: checked
    Accessible.onPressAction: flip()
    Accessible.onToggleAction: flip()
    Keys.onSpacePressed: flip()
    Keys.onReturnPressed: flip()

    FocusRing { look: control.look; target: control }
    Rectangle {
        x: control.checked ? control.width - width - 3 : 3
        anchors.verticalCenter: parent.verticalCenter
        width: 20
        height: 20
        radius: 10
        color: "#FFFFFF"
        Behavior on x { NumberAnimation { duration: Theme.durationHover; easing.type: Easing.OutCubic } }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: control.flip()
    }
}

// A choice shown as a picture, with its name below. The content goes in the
// picture; the chosen one has a ring of the accent.
import QtQuick
import org.kde.kirigami as Kirigami
import "lunaria"

Item {
    id: tile
    required property var look
    property string text: ""
    property bool checked: false
    property real pictureHeight: 72
    property color fill: look.groove
    readonly property real radius: 12
    default property alias picture: frame.data
    signal clicked()

    implicitWidth: 112
    implicitHeight: pictureHeight + name.implicitHeight + 8
    activeFocusOnTab: true
    Accessible.role: Accessible.RadioButton
    Accessible.name: text
    Accessible.checked: checked
    Accessible.onPressAction: clicked()
    Keys.onSpacePressed: clicked()
    Keys.onReturnPressed: clicked()

    Rectangle {
        anchors { fill: frame; margins: -4 }
        radius: tile.radius + 4
        color: "transparent"
        border.width: 2
        border.color: tile.look.accent
        opacity: tile.checked ? 1 : tile.activeFocus ? 0.6 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durationHover } }
    }
    Rectangle {
        id: frame
        width: parent.width
        height: tile.pictureHeight
        radius: tile.radius
        color: tile.fill
        scale: area.pressed ? 0.97 : 1
        Behavior on scale { NumberAnimation { duration: Theme.durationPress; easing.type: Easing.OutCubic } }
    }
    Text {
        id: name
        anchors { top: frame.bottom; topMargin: 8; horizontalCenter: parent.horizontalCenter }
        width: Math.min(implicitWidth, parent.width)
        elide: Text.ElideRight
        text: tile.text
        color: tile.checked ? tile.look.text : tile.look.muted
        font.pointSize: Kirigami.Theme.defaultFont.pointSize
        font.weight: tile.checked ? Font.DemiBold : Font.Normal
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: tile.clicked()
    }
}

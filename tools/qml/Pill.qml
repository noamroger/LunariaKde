// A rounded "capsule" in the taskbar, as in the LunariaOS Activity Bar.
import QtQuick
import org.kde.kirigami as Kirigami

Rectangle {
    id: pill
    property color tint: "transparent"
    property bool active: false
    signal clicked()
    signal scrolled(int direction)   // wheel: 1 up, -1 down
    default property alias content: row.data

    implicitWidth: row.implicitWidth + height * 0.8
    radius: height / 2
    color: Qt.rgba(1, 1, 1, mouse.containsMouse || active ? 0.14 : 0.06)
    border.width: 1
    border.color: tint.a > 0 ? Qt.rgba(tint.r, tint.g, tint.b, 0.55) : Qt.rgba(1, 1, 1, 0.26)
    Behavior on color { ColorAnimation { duration: Theme.durationHover } }
    Behavior on implicitWidth { NumberAnimation { duration: Theme.durationResize; easing.type: Easing.OutCubic } }

    // album tint glowing from the left, like the music pill in the videos
    Rectangle {
        anchors.fill: parent
        radius: parent.radius
        visible: pill.tint.a > 0
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Qt.rgba(pill.tint.r, pill.tint.g, pill.tint.b, 0.45) }
            GradientStop { position: 1; color: Qt.rgba(pill.tint.r, pill.tint.g, pill.tint.b, 0.0) }
        }
    }

    // under the content, so that an item of the pill can take its own clicks
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: pill.clicked()
        onWheel: wheel => { if (wheel.angleDelta.y !== 0) pill.scrolled(wheel.angleDelta.y > 0 ? 1 : -1); }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: Kirigami.Units.smallSpacing * 1.5
    }

    scale: mouse.pressed ? 0.94 : 1
    Behavior on scale { NumberAnimation { duration: Theme.durationPress; easing.type: Easing.OutCubic } }
}

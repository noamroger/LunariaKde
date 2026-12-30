// Round glass button with a line icon (SVG path in a 24x24 box). Used by
// the lock screen and the login screen.
import QtQuick
import QtQuick.Shapes

Rectangle {
    id: button

    property real size: 44
    property string glyph: ""
    property bool filled: false
    property string tooltip: ""
    signal clicked()

    width: size
    height: size
    radius: size / 2
    color: filled ? Theme.accent : Qt.rgba(1, 1, 1, mouse.containsMouse ? 0.3 : 0.18)
    border.width: filled ? 0 : 1
    border.color: Qt.rgba(1, 1, 1, 0.3)
    scale: mouse.pressed ? 0.92 : 1
    Behavior on scale { NumberAnimation { duration: Theme.durationPress; easing.type: Easing.OutCubic } }
    Behavior on color { ColorAnimation { duration: Theme.durationHover } }

    Shape {
        anchors.centerIn: parent
        width: 24
        height: 24
        scale: button.size / 44 * 0.9
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: Theme.glassText
            strokeWidth: 2
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: button.glyph }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
}

// Small cross; while a notification is on the desktop, a ring around it shows
// the time left.
import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import "lunaria"

Item {
    id: button
    property real remaining: -1
    property bool highlighted: false
    property string label: ""
    signal clicked()
    implicitWidth: Math.round(Kirigami.Units.gridUnit * 1.15)
    implicitHeight: implicitWidth
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: label
    Accessible.onPressAction: clicked()
    Keys.onSpacePressed: clicked()
    Keys.onReturnPressed: clicked()

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: Qt.rgba(1, 1, 1, area.containsMouse ? 0.22 : button.highlighted ? 0.10 : 0)
        border.width: button.activeFocus ? 2 : 0
        border.color: Theme.accentHover
        Behavior on color { ColorAnimation { duration: Theme.durationHover } }
    }
    ProgressRing {
        anchors.fill: parent
        visible: button.remaining >= 0
        value: button.remaining
        thickness: 1.5
        color: Qt.rgba(1, 1, 1, 0.45)
    }
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: Qt.rgba(1, 1, 1, button.highlighted || area.containsMouse ? 0.95 : 0.7)
            strokeWidth: 1.5
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            startX: button.width * 0.34; startY: button.width * 0.34
            PathLine { x: button.width * 0.66; y: button.width * 0.66 }
            PathMove { x: button.width * 0.66; y: button.width * 0.34 }
            PathLine { x: button.width * 0.34; y: button.width * 0.66 }
        }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        anchors.margins: -Kirigami.Units.smallSpacing
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
}

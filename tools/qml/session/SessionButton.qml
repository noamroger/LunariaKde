// Round glass button of the session screens: a line icon (SVG path in a 24x24
// box), a label under it, and a ring that empties while a countdown runs.
import QtQuick
import QtQuick.Shapes

Item {
    id: button
    property real size: 44
    property string glyph: ""
    property string label: ""           // always read by screen readers
    property bool showLabel: false
    property bool primary: false        // filled with the accent
    property real progress: -1          // 0 to 1 draws the ring
    property string fontFamily: "DM Sans"
    property real fontSize: Math.round(size * 0.2)
    property alias picture: glass.picture
    property alias track: glass.track
    signal clicked()

    // KDE's own strings carry "&" shortcuts: "&Restart", or "再起動(&R)"
    readonly property string plainLabel: label.replace(/\s*\(&.\)|&/g, "")
    readonly property bool lit: mouse.containsMouse || activeFocus

    implicitWidth: showLabel ? Math.max(size, Math.min(text.implicitWidth, size * 1.7)) : size
    implicitHeight: showLabel ? size + text.anchors.topMargin + text.height : size
    activeFocusOnTab: true

    Accessible.role: Accessible.Button
    Accessible.name: plainLabel
    Accessible.focusable: true
    Accessible.onPressAction: clicked()
    Keys.onReturnPressed: clicked()
    Keys.onEnterPressed: clicked()
    Keys.onSpacePressed: clicked()

    Item {
        id: disc
        anchors.horizontalCenter: parent.horizontalCenter
        width: button.size
        height: button.size
        scale: mouse.pressed ? 0.94 : button.lit ? 1.05 : 1
        Behavior on scale { NumberAnimation { duration: Theme.durationHover; easing.type: Easing.OutCubic } }

        // focus halo, outside the disc
        Rectangle {
            anchors.fill: parent
            anchors.margins: -Math.max(3, button.size * 0.055)
            radius: width / 2
            color: "transparent"
            border.width: Math.max(2, button.size * 0.022)
            border.color: Qt.rgba(1, 1, 1, 0.85)
            opacity: button.activeFocus && button.progress < 0 ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.durationHover } }
        }
        Frost {
            id: glass
            anchors.fill: parent
            tint: button.primary ? Theme.accent : button.lit ? "#FFFFFF" : Theme.glass
            tintStrength: button.primary ? 1 : button.lit ? 0.24 : 0.48
            rimStrength: button.primary ? 0.35 : button.lit ? 0.45 : 0.26
        }
        Shape {
            anchors.centerIn: parent
            width: 24
            height: 24
            scale: button.size / 24 * (button.size > 60 ? 0.42 : 0.5)
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: Theme.glassText
                strokeWidth: 1.9
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin
                PathSvg { path: button.glyph }
            }
        }
        Shape {
            anchors.fill: parent
            anchors.margins: -Math.round(button.size * 0.09)
            visible: button.progress >= 0
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: Theme.glassText
                strokeWidth: Math.max(3, button.size * 0.035)
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                PathAngleArc {
                    centerX: disc.width / 2 + Math.round(button.size * 0.09)
                    centerY: centerX
                    radiusX: disc.width / 2 + button.size * 0.07
                    radiusY: radiusX
                    startAngle: -90
                    sweepAngle: 360 * ring.value
                }
            }
            QtObject {
                id: ring
                property real value: Math.max(0, button.progress)
                Behavior on value { NumberAnimation { duration: 1000 } }
            }
        }
    }
    Text {
        id: text
        visible: button.showLabel
        anchors.top: disc.bottom
        anchors.topMargin: Math.round(button.size * 0.2)
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(implicitWidth, button.size * 1.7)
        text: button.plainLabel
        color: Theme.glassText
        opacity: button.lit || button.primary ? 1 : 0.82
        font.family: button.fontFamily
        font.pixelSize: button.fontSize
        font.weight: Font.Medium
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
}

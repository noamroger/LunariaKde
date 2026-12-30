// The LunariaOS passage between two screens: a soft dark disc that grows from
// the middle until it covers everything.
import QtQuick
import QtQuick.Shapes

Item {
    id: iris
    property int duration: Theme.durationReveal
    property color color: "#05080D"
    readonly property bool running: grow.running
    signal finished()

    function start() {
        if (!grow.running) {
            visible = true;
            grow.start();
        }
    }
    visible: false
    clip: true

    Shape {
        id: disc
        // the edge of the disc fades out, so it must go past the corners
        readonly property real full: Math.hypot(iris.width, iris.height) * 1.35
        anchors.centerIn: parent
        width: 1000
        height: 1000
        scale: 0
        ShapePath {
            strokeColor: "transparent"
            fillGradient: RadialGradient {
                centerX: 500; centerY: 500
                focalX: 500; focalY: 500
                centerRadius: 500
                GradientStop { position: 0; color: iris.color }
                GradientStop { position: 0.76; color: iris.color }
                GradientStop { position: 1; color: Qt.rgba(iris.color.r, iris.color.g, iris.color.b, 0) }
            }
            PathSvg { path: "M0 0 H1000 V1000 H0 Z" }  // PathRectangle needs Qt 6.8
        }
    }
    NumberAnimation {
        id: grow
        target: disc
        property: "scale"
        from: 0
        to: disc.full / 1000
        duration: iris.duration
        easing.type: Easing.InOutCubic
        onFinished: iris.finished()
    }
}

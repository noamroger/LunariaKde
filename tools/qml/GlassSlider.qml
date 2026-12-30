// Slider on glass: a thick rounded track filled up to a white knob.
// "moved" is emitted while the user drags, clicks, scrolls or uses the arrow
// keys; the owner writes the value back (value: ..., onMoved: v => ...).
import QtQuick

Item {
    id: slider
    property real value: 0          // from 0 to 1
    property real step: 0.05        // wheel and arrow keys
    property color fill: Theme.accent
    property string label: ""       // read by screen readers
    readonly property bool pressed: area.pressed
    signal moved(real value)

    readonly property real ratio: Math.max(0, Math.min(1, value))
    implicitWidth: 180
    implicitHeight: 24
    opacity: enabled ? 1 : 0.4
    activeFocusOnTab: true

    function set(v) { slider.moved(Math.max(0, Math.min(1, v))); }

    Accessible.role: Accessible.Slider
    Accessible.name: label
    Accessible.focusable: true
    Accessible.onIncreaseAction: set(value + step)
    Accessible.onDecreaseAction: set(value - step)
    Keys.onRightPressed: set(value + step)
    Keys.onUpPressed: set(value + step)
    Keys.onLeftPressed: set(value - step)
    Keys.onDownPressed: set(value - step)

    Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: Math.round(slider.height * 0.5)
        radius: height / 2
        color: Qt.rgba(1, 1, 1, 0.14)
        Rectangle {
            width: knob.x + knob.width / 2 + height / 2
            height: parent.height
            radius: parent.radius
            color: slider.fill
        }
    }
    Rectangle {
        id: knob
        x: slider.ratio * (slider.width - width)
        anchors.verticalCenter: parent.verticalCenter
        width: Math.round(slider.height * 0.75)
        height: width
        radius: width / 2
        color: Theme.glassText
        border.width: slider.activeFocus ? 2 : 0
        border.color: Theme.accentHover
        scale: area.pressed ? 1.12 : 1
        Behavior on scale { NumberAnimation { duration: Theme.durationPress; easing.type: Easing.OutCubic } }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        preventStealing: true
        function at(x) { slider.set((x - knob.width / 2) / (width - knob.width)); }
        onPressed: mouse => at(mouse.x)
        onPositionChanged: mouse => at(mouse.x)
        onWheel: wheel => slider.set(slider.value + (wheel.angleDelta.y > 0 ? slider.step : -slider.step))
    }
}

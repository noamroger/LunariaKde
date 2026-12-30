// Shows which control the keyboard is on.
import QtQuick

Rectangle {
    required property var look
    required property Item target
    anchors.fill: parent
    anchors.margins: -3
    visible: target.activeFocus
    radius: Math.min(height / 2, target.radius === undefined ? 12 : target.radius + 3)
    color: "transparent"
    border.width: 2
    border.color: look.accent
}

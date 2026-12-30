// A small drawing of the desktop, light or dark, with the accent in use.
import QtQuick

Item {
    id: mini
    property bool dark: false
    property color accent: "#4781FF"
    property real corner: 12
    readonly property color sheet: dark ? "#17191D" : "#FFFFFF"
    readonly property color ink: dark ? "#F2F4F7" : "#15191F"

    Rectangle {
        anchors.fill: parent
        radius: mini.corner
        gradient: Gradient {
            GradientStop { position: 0; color: mini.dark ? "#0B1424" : "#A9CDF5" }
            GradientStop { position: 1; color: mini.dark ? "#22345A" : "#E3EEFB" }
        }
    }
    Rectangle {
        x: parent.width * 0.2
        y: parent.height * 0.16
        width: parent.width * 0.6
        height: parent.height * 0.54
        radius: 6
        color: mini.sheet
        Rectangle { x: 7; y: 8; width: parent.width * 0.42; height: 4; radius: 2; color: mini.ink; opacity: 0.75 }
        Rectangle { x: 7; y: 17; width: parent.width * 0.62; height: 3; radius: 1.5; color: mini.ink; opacity: 0.25 }
        Rectangle { x: 7; y: parent.height - 14; width: parent.width * 0.3; height: 8; radius: 4; color: mini.accent }
    }
    Rectangle {
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 5 }
        width: parent.width - 14
        height: 9
        radius: 4.5
        color: "#0E1923"
        opacity: 0.85
        Rectangle { x: 4; anchors.verticalCenter: parent.verticalCenter; width: 4; height: 4; radius: 2; color: "#FFFFFF" }
    }
}

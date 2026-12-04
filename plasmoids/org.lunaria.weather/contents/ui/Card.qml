// Frosted card of the bottom row
import QtQuick

Rectangle {
    property bool darkSky: false
    radius: 14
    color: darkSky ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(1, 1, 1, 0.42)
    border.width: 1
    border.color: Qt.rgba(1, 1, 1, darkSky ? 0.12 : 0.45)
    Behavior on color { ColorAnimation { duration: 600 } }
}

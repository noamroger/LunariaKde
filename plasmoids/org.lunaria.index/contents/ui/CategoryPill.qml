// A category pill ("All apps", "Development", "Games"…)
import QtQuick
import org.kde.plasma.components as PC3
import org.kde.kirigami as Kirigami
import "lunaria"

Rectangle {
    id: pill

    property alias text: label.text
    property bool selected: false

    signal clicked()

    readonly property color accent: Kirigami.Theme.highlightColor

    height: Math.round(Kirigami.Units.gridUnit * 1.6)
    width: label.implicitWidth + Math.round(Kirigami.Units.gridUnit * 1.4)
    radius: height / 2
    // LunariaOS: the selected pill is white with dark text, the others
    // light grey glass with a thin rim
    color: selected ? "#FFFFFF"
                    : Qt.rgba(1, 1, 1, mouse.containsMouse ? 0.26 : 0.18)
    border.width: 1
    border.color: Qt.rgba(1, 1, 1, selected ? 0.9 : 0.28)
    Behavior on color { ColorAnimation { duration: Kirigami.Units.shortDuration } }

    PC3.Label {
        id: label
        anchors.centerIn: parent
        font: Kirigami.Theme.smallFont
        color: pill.selected ? Theme.ink : Kirigami.Theme.textColor
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: pill.clicked()
    }
}

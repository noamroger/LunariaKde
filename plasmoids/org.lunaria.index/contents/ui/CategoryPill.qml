// A category pill ("All apps", "Development", "Games"…)
import QtQuick
import org.kde.plasma.components as PC3
import org.kde.kirigami as Kirigami

Rectangle {
    id: pill

    property alias text: label.text
    property bool selected: false

    signal clicked()

    readonly property color accent: Kirigami.Theme.highlightColor

    height: Math.round(Kirigami.Units.gridUnit * 1.6)
    width: label.implicitWidth + Math.round(Kirigami.Units.gridUnit * 1.4)
    radius: height / 2
    color: selected ? accent
                    : Qt.rgba(1, 1, 1, mouse.containsMouse ? 0.16 : 0.08)
    border.width: 1
    border.color: Qt.rgba(1, 1, 1, selected ? 0.25 : 0.14)
    Behavior on color { ColorAnimation { duration: Kirigami.Units.shortDuration } }

    PC3.Label {
        id: label
        anchors.centerIn: parent
        font: Kirigami.Theme.smallFont
        color: pill.selected ? "#FFFFFF" : Kirigami.Theme.textColor
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: pill.clicked()
    }
}

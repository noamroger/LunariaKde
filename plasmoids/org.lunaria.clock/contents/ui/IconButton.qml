// Round button with a symbol, for the panel of the clock.
import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import "lunaria"

Rectangle {
    id: button
    property alias icon: symbol.source
    property string label: ""       // tooltip, and read by screen readers
    property bool filled: false
    property real size: Kirigami.Units.gridUnit * 1.7
    signal clicked()

    implicitWidth: size
    implicitHeight: size
    radius: height / 2
    color: filled ? (area.containsMouse ? Theme.accentHover : Theme.accent)
                  : Qt.rgba(1, 1, 1, area.containsMouse ? 0.18 : 0.08)
    border.width: activeFocus ? 2 : 0
    border.color: filled ? Theme.glassText : Theme.accentHover
    scale: area.pressed ? 0.92 : 1
    activeFocusOnTab: true
    Behavior on scale { NumberAnimation { duration: Theme.durationPress; easing.type: Easing.OutCubic } }
    Behavior on color { ColorAnimation { duration: Theme.durationHover } }

    Accessible.role: Accessible.Button
    Accessible.name: label
    Accessible.onPressAction: clicked()
    Keys.onSpacePressed: clicked()
    Keys.onReturnPressed: clicked()

    Kirigami.Icon {
        id: symbol
        anchors.centerIn: parent
        width: Math.round(button.height * 0.55); height: width
        color: Theme.glassText
        isMask: true
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
    PlasmaComponents.ToolTip { text: button.label; visible: area.containsMouse && text !== ""; delay: 600 }
}

// Outlined pill with a text, filled with the accent when it is the main action.
import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import "lunaria"

Rectangle {
    id: button
    property string text
    property string icon
    property bool primary: false
    signal clicked()

    implicitWidth: content.implicitWidth + Kirigami.Units.gridUnit * 1.3
    implicitHeight: Math.round(Kirigami.Units.gridUnit * 1.6)
    radius: height / 2
    color: primary ? (area.containsMouse ? Theme.accentHover : Theme.accent) : Qt.rgba(1, 1, 1, area.containsMouse ? 0.16 : 0.05)
    border.width: activeFocus ? 2 : primary ? 0 : 1
    border.color: activeFocus ? Theme.accentHover : Qt.rgba(1, 1, 1, 0.26)
    opacity: enabled ? 1 : 0.4
    activeFocusOnTab: true
    scale: area.pressed ? 0.95 : 1
    Behavior on color { ColorAnimation { duration: Theme.durationHover } }
    Behavior on scale { NumberAnimation { duration: Theme.durationPress; easing.type: Easing.OutCubic } }

    Accessible.role: Accessible.Button
    Accessible.name: text
    Accessible.onPressAction: clicked()
    Keys.onSpacePressed: clicked()
    Keys.onReturnPressed: clicked()

    Row {
        id: content
        anchors.centerIn: parent
        spacing: Kirigami.Units.smallSpacing
        Kirigami.Icon {
            anchors.verticalCenter: parent.verticalCenter
            visible: button.icon !== ""
            width: Kirigami.Units.iconSizes.small; height: width
            source: button.icon
            color: Theme.glassText
            isMask: true
        }
        PlasmaComponents.Label {
            anchors.verticalCenter: parent.verticalCenter
            text: button.text
            color: Theme.glassText
            font.weight: Font.Medium
        }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
}

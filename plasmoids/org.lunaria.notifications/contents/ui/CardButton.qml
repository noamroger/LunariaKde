// Rounded button on glass: blue when it is the main one, outlined otherwise.
import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import "lunaria"

Rectangle {
    id: button
    property string text: ""
    property string iconName: ""
    property bool primary: false
    signal clicked()

    readonly property bool iconOnly: text === ""
    property string label: text       // read by screen readers
    implicitHeight: Math.round(Kirigami.Units.gridUnit * 1.6)
    implicitWidth: iconOnly ? implicitHeight : content.implicitWidth + Kirigami.Units.largeSpacing * 2.4
    radius: height / 2
    color: primary ? (area.containsMouse ? Theme.accentHover : Theme.accent)
                   : Qt.rgba(1, 1, 1, area.containsMouse ? 0.16 : 0.07)
    border.width: activeFocus ? 2 : primary ? 0 : 1
    border.color: activeFocus ? Theme.accentHover : Qt.rgba(1, 1, 1, 0.22)
    opacity: enabled ? 1 : 0.45
    scale: area.pressed ? 0.95 : 1
    activeFocusOnTab: true
    Behavior on color { ColorAnimation { duration: Theme.durationHover } }
    Behavior on scale { NumberAnimation { duration: Theme.durationPress; easing.type: Easing.OutCubic } }

    Accessible.role: Accessible.Button
    Accessible.name: label
    Accessible.onPressAction: clicked()
    Keys.onSpacePressed: clicked()
    Keys.onReturnPressed: clicked()
    Keys.onEnterPressed: clicked()

    Row {
        id: content
        anchors.centerIn: parent
        spacing: Kirigami.Units.smallSpacing
        Kirigami.Icon {
            visible: button.iconName !== ""
            anchors.verticalCenter: parent.verticalCenter
            width: Kirigami.Units.iconSizes.small; height: width
            source: button.iconName
            color: Theme.glassText
            isMask: true
        }
        PlasmaComponents.Label {
            visible: !button.iconOnly
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, button.width - Kirigami.Units.largeSpacing * 1.6)
            text: button.text
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: Theme.glassText
            renderType: Text.QtRendering   // see NotificationCard
            font.weight: button.primary ? Font.DemiBold : Font.Medium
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

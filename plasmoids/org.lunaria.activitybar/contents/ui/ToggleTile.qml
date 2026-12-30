// A switch of the control center: a round icon, blue when on, a title and its
// state. The arrow, if any, opens the page of the tile.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import "lunaria"

Rectangle {
    id: tile
    property string icon
    property string title
    property string detail
    property bool on: false
    property bool hasPage: false
    signal toggled()
    signal opened()

    Layout.fillWidth: true
    Layout.preferredWidth: 1         // equal columns
    implicitHeight: Math.round(Kirigami.Units.gridUnit * 3.1)
    radius: Theme.radiusCard
    color: Qt.rgba(1, 1, 1, area.containsMouse ? 0.13 : on ? 0.1 : 0.06)
    border.width: activeFocus ? 2 : 1
    border.color: activeFocus ? Theme.accentHover : Qt.rgba(1, 1, 1, 0.07)
    activeFocusOnTab: true
    scale: area.pressed ? 0.97 : 1
    Behavior on color { ColorAnimation { duration: Theme.durationHover } }
    Behavior on scale { NumberAnimation { duration: Theme.durationPress; easing.type: Easing.OutCubic } }

    Accessible.role: Accessible.CheckBox
    Accessible.name: title
    Accessible.description: detail
    Accessible.checkable: true
    Accessible.checked: on
    Accessible.onPressAction: toggled()
    Accessible.onToggleAction: toggled()
    Keys.onSpacePressed: toggled()
    Keys.onReturnPressed: toggled()
    Keys.onRightPressed: event => { if (hasPage) opened(); else event.accepted = false; }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: tile.toggled()
    }
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Kirigami.Units.smallSpacing * 2
        anchors.rightMargin: tile.hasPage ? 2 : Kirigami.Units.smallSpacing * 2
        spacing: Kirigami.Units.smallSpacing * 2
        Rectangle {
            Layout.preferredWidth: Math.round(Kirigami.Units.gridUnit * 1.9)
            Layout.preferredHeight: Layout.preferredWidth
            radius: width / 2
            color: tile.on ? Theme.accent : Qt.rgba(1, 1, 1, 0.12)
            Behavior on color { ColorAnimation { duration: Theme.durationHover } }
            Kirigami.Icon {
                anchors.centerIn: parent
                width: Math.round(parent.width * 0.52); height: width
                source: tile.icon
                color: Theme.glassText
                isMask: true
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            PlasmaComponents.Label {
                Layout.fillWidth: true
                text: tile.title
                color: Theme.glassText
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            PlasmaComponents.Label {
                Layout.fillWidth: true
                visible: text !== ""
                text: tile.detail
                color: Qt.rgba(1, 1, 1, 0.68)
                font: Kirigami.Theme.smallFont
                elide: Text.ElideRight
            }
        }
        IconButton {
            visible: tile.hasPage
            Layout.fillHeight: true
            Layout.topMargin: 2
            Layout.bottomMargin: 2
            implicitWidth: Math.round(Kirigami.Units.gridUnit * 1.5)
            radius: Theme.radiusItem
            flat: true
            iconSize: Kirigami.Units.iconSizes.small
            icon: "go-next-symbolic"
            Accessible.name: i18n("%1: more", tile.title)
            onClicked: tile.opened()
        }
    }
}

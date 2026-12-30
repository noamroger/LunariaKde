// A row of a list: icon, title, state, and whatever is put in it on the right.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import "lunaria"

Rectangle {
    id: row
    property string icon
    property string title
    property string detail
    property bool selected: false
    property bool clickable: true
    default property alias trailing: trailing.data
    property alias below: below.data     // extra content under the row
    signal clicked()

    implicitHeight: column.implicitHeight + Kirigami.Units.smallSpacing * 3
    radius: Theme.radiusCard
    color: Qt.rgba(1, 1, 1, clickable && area.containsMouse ? 0.13 : selected ? 0.1 : 0.05)
    border.width: activeFocus ? 2 : 1
    border.color: activeFocus ? Theme.accentHover : Qt.rgba(1, 1, 1, 0.07)
    activeFocusOnTab: clickable
    Behavior on color { ColorAnimation { duration: Theme.durationHover } }

    Accessible.role: clickable ? Accessible.Button : Accessible.ListItem
    Accessible.name: title
    Accessible.description: detail
    Accessible.onPressAction: if (clickable) clicked()
    Keys.onSpacePressed: if (clickable) clicked()
    Keys.onReturnPressed: if (clickable) clicked()

    MouseArea {
        id: area
        anchors.fill: parent
        enabled: row.clickable
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: row.clicked()
    }
    ColumnLayout {
        id: column
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: Kirigami.Units.smallSpacing * 2.5
        anchors.rightMargin: Kirigami.Units.smallSpacing * 2
        spacing: Kirigami.Units.smallSpacing
        RowLayout {
            spacing: Kirigami.Units.smallSpacing * 2.5
            Layout.minimumHeight: Math.round(Kirigami.Units.gridUnit * 1.8)
            Kirigami.Icon {
                visible: row.icon !== ""
                Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                Layout.preferredHeight: Layout.preferredWidth
                source: row.icon
                color: row.selected ? Theme.accentHover : Theme.glassText
                isMask: row.icon.endsWith("-symbolic")
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    text: row.title
                    textFormat: Text.PlainText
                    color: Theme.glassText
                    font.weight: row.selected ? Font.DemiBold : Font.Medium
                    elide: Text.ElideRight
                }
                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    visible: text !== ""
                    text: row.detail
                    textFormat: Text.PlainText
                    color: Qt.rgba(1, 1, 1, 0.68)
                    font: Kirigami.Theme.smallFont
                    elide: Text.ElideRight
                }
            }
            RowLayout {
                id: trailing
                spacing: Kirigami.Units.smallSpacing
            }
        }
        ColumnLayout {
            id: below
            Layout.fillWidth: true
            visible: children.length > 0 && visibleChildren.length > 0
        }
    }
}

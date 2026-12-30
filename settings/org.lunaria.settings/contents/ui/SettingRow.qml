// One setting: a name, a line of explanation and its control on the right, or
// below ("wide") when it needs the room.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Item {
    id: row
    required property var look
    property string title: ""
    property string note: ""
    property bool wide: false
    default property alias control: slot.data
    Layout.fillWidth: true
    implicitHeight: grid.implicitHeight + 2 * Kirigami.Units.largeSpacing * 1.4

    Rectangle {   // hairline above every row but the first
        visible: row.y > 0
        anchors { left: parent.left; right: parent.right; margins: Kirigami.Units.largeSpacing * 2 }
        height: 1
        color: row.look.line
    }
    GridLayout {
        id: grid
        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; margins: Kirigami.Units.largeSpacing * 2 }
        columns: row.wide ? 1 : 2
        columnSpacing: Kirigami.Units.largeSpacing * 2
        rowSpacing: Kirigami.Units.largeSpacing * 1.2
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            Text {
                Layout.fillWidth: true
                text: row.title
                color: row.look.text
                font.pointSize: Kirigami.Theme.defaultFont.pointSize + 1
                wrapMode: Text.WordWrap
            }
            Text {
                Layout.fillWidth: true
                visible: text !== ""
                text: row.note
                color: row.look.muted
                font.pointSize: Kirigami.Theme.defaultFont.pointSize
                wrapMode: Text.WordWrap
            }
        }
        Item {
            id: slot
            Layout.fillWidth: row.wide
            Layout.alignment: Qt.AlignVCenter | (row.wide ? Qt.AlignLeft : Qt.AlignRight)
            implicitWidth: row.wide ? 0 : childrenRect.width
            implicitHeight: childrenRect.height
        }
    }
}

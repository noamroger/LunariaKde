// A white (or dark) card with a title, holding rows.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: card
    required property var look
    property string title: ""
    default property alias content: body.data
    Layout.fillWidth: true
    spacing: Kirigami.Units.smallSpacing * 1.5

    Text {
        visible: card.title !== ""
        text: card.title
        color: card.look.muted
        font.pointSize: Kirigami.Theme.defaultFont.pointSize
        font.weight: Font.DemiBold
        leftPadding: Kirigami.Units.largeSpacing
        Accessible.role: Accessible.Heading
    }
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: body.implicitHeight
        radius: 14
        color: card.look.card
        border.width: 1
        border.color: card.look.line
        ColumnLayout {
            id: body
            anchors { left: parent.left; right: parent.right }
            spacing: 0
        }
    }
}

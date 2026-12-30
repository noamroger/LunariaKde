// One search result, the same in the Index launcher and in KRunner: icon,
// title, dimmed details. "best" is the larger card of the best match. "header"
// is the name of the group, written above the first result of each group.
// Only draws: the owner handles the pointer and the keyboard.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3

Item {
    id: row
    property string title
    property string subtitle
    property var icon
    property string fallbackIcon
    property string header
    property bool best: false
    property bool current: false
    property bool pressed: false
    property bool multiLine: false
    readonly property alias iconItem: picture
    readonly property alias body: body      // the part that can be clicked
    default property alias trailing: extras.data

    readonly property real gu: Kirigami.Units.gridUnit

    implicitWidth: gu * 20
    implicitHeight: headerLabel.height + body.height

    PC3.Label {
        id: headerLabel
        x: Math.round(row.gu * 0.6)
        width: parent.width - 2 * x
        height: row.header.length > 0 ? Math.round(row.gu * 1.7) : 0
        visible: row.header.length > 0
        verticalAlignment: Text.AlignBottom
        bottomPadding: Math.round(row.gu * 0.25)
        text: row.header
        textFormat: Text.PlainText
        elide: Text.ElideRight
        color: Theme.glassText
        opacity: 0.6
        font.pointSize: Kirigami.Theme.smallFont.pointSize
        font.weight: Font.DemiBold
    }

    Rectangle {
        id: body
        anchors.top: headerLabel.bottom
        width: parent.width
        height: Math.max(Math.round(row.gu * (row.best ? 3.2 : 2)), texts.implicitHeight + Math.round(row.gu * 0.6))
        radius: row.best ? Theme.radiusCard : Theme.radiusItem
        color: Qt.rgba(1, 1, 1, row.pressed ? 0.22 : row.current ? 0.15 : row.best ? 0.06 : 0)
        Behavior on color { ColorAnimation { duration: Theme.durationPress; easing.type: Easing.OutCubic } }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Math.round(row.gu * 0.6)
            anchors.rightMargin: Math.round(row.gu * 0.5)
            spacing: Math.round(row.gu * (row.best ? 0.7 : 0.6))

            Kirigami.Icon {
                id: picture
                Layout.preferredWidth: row.best ? Kirigami.Units.iconSizes.large * 0.875
                                               : Kirigami.Units.iconSizes.smallMedium
                Layout.preferredHeight: Layout.preferredWidth
                source: row.icon ?? ""
                fallback: row.fallbackIcon || "unknown"
                animated: false
            }
            GridLayout {
                id: texts
                Layout.fillWidth: true
                columns: row.best || row.multiLine ? 1 : 2
                rowSpacing: 0
                columnSpacing: Math.round(row.gu * 0.5)

                PC3.Label {
                    Layout.fillWidth: texts.columns === 1 || row.subtitle.length === 0
                    Layout.maximumWidth: texts.columns === 1 ? -1 : Math.ceil(implicitWidth)
                    text: row.title
                    textFormat: row.multiLine ? Text.StyledText : Text.PlainText
                    wrapMode: row.multiLine ? Text.WordWrap : Text.NoWrap
                    maximumLineCount: row.multiLine ? 99 : 1
                    elide: row.multiLine ? Text.ElideNone : Text.ElideMiddle
                    color: Theme.glassText
                    font.weight: row.best ? Font.DemiBold : Font.Normal
                }
                PC3.Label {
                    Layout.fillWidth: true
                    visible: row.subtitle.length > 0
                    text: row.subtitle
                    textFormat: Text.PlainText
                    maximumLineCount: 1
                    elide: Text.ElideMiddle
                    color: Theme.glassText
                    opacity: 0.6
                    font: Kirigami.Theme.smallFont
                }
            }
            Row {
                id: extras
                spacing: Math.round(row.gu * 0.2)
            }
        }
    }
}

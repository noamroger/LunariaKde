// A row with an icon, a title and an optional subtitle (search results,
// "View all apps").
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PC3
import org.kde.kirigami as Kirigami
import org.kde.ksvg as KSvg

FocusScope {
    id: row

    property string text
    property string subtitle
    property var iconSource
    property string iconName
    property string fallbackIcon
    property bool current: false
    readonly property bool hovered: mouse.containsMouse

    signal triggered()

    implicitHeight: Math.round(Kirigami.Units.gridUnit * 2.4)
    activeFocusOnTab: true

    KSvg.FrameSvgItem {
        anchors.fill: parent
        imagePath: "widgets/viewitem"
        prefix: "hover"
        opacity: row.hovered || row.current || row.activeFocus ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Kirigami.Units.shortDuration } }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Kirigami.Units.largeSpacing
        anchors.rightMargin: Kirigami.Units.largeSpacing
        spacing: Kirigami.Units.largeSpacing

        Kirigami.Icon {
            Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
            Layout.preferredHeight: Layout.preferredWidth
            source: row.iconSource !== undefined && row.iconSource !== null ? row.iconSource : row.iconName
            fallback: row.fallbackIcon
        }
        PC3.Label {
            text: row.text
            elide: Text.ElideRight
            Layout.fillWidth: row.subtitle.length === 0
            Layout.maximumWidth: row.subtitle.length > 0 ? implicitWidth : -1
        }
        PC3.Label {
            visible: row.subtitle.length > 0
            Layout.fillWidth: true
            text: row.subtitle
            elide: Text.ElideRight
            opacity: 0.6
            font: Kirigami.Theme.smallFont
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: row.triggered()
    }
}

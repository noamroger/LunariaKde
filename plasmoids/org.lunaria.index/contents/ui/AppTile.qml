// One app in the Index grid (icon above its name) or list (icon then name).
import QtQuick
import org.kde.plasma.components as PC3
import org.kde.kirigami as Kirigami
import org.kde.ksvg as KSvg

Item {
    id: tile

    required property int index
    required property var model
    property bool listMode: false
    readonly property bool current: GridView.isCurrentItem && GridView.view.activeFocus

    signal triggered()

    width: GridView.view.cellWidth
    height: GridView.view.cellHeight

    KSvg.FrameSvgItem {
        anchors.fill: parent
        anchors.margins: Math.round(Kirigami.Units.smallSpacing / 2)
        imagePath: "widgets/viewitem"
        prefix: "hover"
        opacity: mouse.containsMouse || tile.current ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Kirigami.Units.shortDuration } }
    }

    Kirigami.Icon {
        id: icon
        width: tile.listMode ? Kirigami.Units.iconSizes.medium : Kirigami.Units.iconSizes.large
        height: width
        x: tile.listMode ? Kirigami.Units.largeSpacing : Math.round((tile.width - width) / 2)
        y: tile.listMode ? Math.round((tile.height - height) / 2)
                         : Math.round(tile.height * 0.16)
        source: tile.model.decoration
        animated: false
        scale: mouse.pressed ? 0.9 : 1
        Behavior on scale { NumberAnimation { duration: Kirigami.Units.shortDuration } }
    }

    PC3.Label {
        anchors {
            left: tile.listMode ? icon.right : parent.left
            right: parent.right
            leftMargin: tile.listMode ? Kirigami.Units.largeSpacing : Kirigami.Units.smallSpacing
            rightMargin: Kirigami.Units.smallSpacing
            top: tile.listMode ? undefined : icon.bottom
            topMargin: Kirigami.Units.smallSpacing
            verticalCenter: tile.listMode ? parent.verticalCenter : undefined
        }
        text: tile.model.display || ""
        horizontalAlignment: tile.listMode ? Text.AlignLeft : Text.AlignHCenter
        elide: Text.ElideRight
        maximumLineCount: 1
        font.pointSize: tile.listMode ? Kirigami.Theme.defaultFont.pointSize
                                      : Kirigami.Theme.smallFont.pointSize
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: tile.triggered()
        onContainsMouseChanged: if (containsMouse) tile.GridView.view.currentIndex = tile.index
    }
}

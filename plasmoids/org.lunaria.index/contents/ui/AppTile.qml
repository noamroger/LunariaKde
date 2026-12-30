// One app in the Index grid (icon above its name) or list (icon then name).
import QtQuick
import org.kde.plasma.components as PC3
import org.kde.kirigami as Kirigami
import "lunaria"

Item {
    id: tile

    property var entry
    property bool listMode: false
    property bool current: false

    signal triggered()
    signal menuRequested(real x, real y)
    signal pointed()

    Accessible.role: Accessible.Button
    Accessible.name: entry.name
    Accessible.description: entry.description
    Accessible.onPressAction: triggered()

    Rectangle {
        anchors.fill: parent
        anchors.margins: tile.listMode ? 0 : 2
        radius: tile.listMode ? Theme.radiusItem : Theme.radiusCard
        color: Qt.rgba(1, 1, 1, mouse.pressed ? 0.22 : 0.15)
        opacity: tile.current || mouse.pressed ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durationPress; easing.type: Easing.OutCubic } }
    }

    Kirigami.Icon {
        id: icon
        width: tile.listMode ? Kirigami.Units.iconSizes.medium : Kirigami.Units.iconSizes.large
        height: width
        x: tile.listMode ? Kirigami.Units.largeSpacing : Math.round((tile.width - width) / 2)
        y: tile.listMode ? Math.round((tile.height - height) / 2)
                         : Math.round((tile.height - height - name.implicitHeight - Kirigami.Units.smallSpacing) / 2)
        source: tile.entry.icon
        animated: false
        scale: mouse.pressed ? 0.92 : 1
        Behavior on scale { NumberAnimation { duration: Theme.durationPress; easing.type: Easing.OutCubic } }
    }

    PC3.Label {
        id: name
        x: tile.listMode ? icon.x + icon.width + Kirigami.Units.largeSpacing : Kirigami.Units.smallSpacing
        y: tile.listMode ? Math.round((tile.height - height) / 2)
                         : icon.y + icon.height + Kirigami.Units.smallSpacing
        width: tile.listMode ? Math.min(implicitWidth, tile.width - x - Kirigami.Units.largeSpacing)
                             : tile.width - 2 * x
        text: tile.entry.name
        textFormat: Text.PlainText
        horizontalAlignment: tile.listMode ? Text.AlignLeft : Text.AlignHCenter
        elide: Text.ElideRight
        maximumLineCount: 1
        color: Theme.glassText
        font.pointSize: tile.listMode ? Kirigami.Theme.defaultFont.pointSize
                                      : Kirigami.Theme.smallFont.pointSize
    }
    PC3.Label {
        visible: tile.listMode && width > Kirigami.Units.gridUnit * 2
        x: name.x + name.width + Kirigami.Units.largeSpacing
        y: Math.round((tile.height - height) / 2)
        width: tile.width - x - Kirigami.Units.largeSpacing
        text: tile.entry.description
        textFormat: Text.PlainText
        elide: Text.ElideRight
        maximumLineCount: 1
        color: Theme.glassText
        opacity: 0.6
        font: Kirigami.Theme.smallFont
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        // The popup can open, or the list scroll, under a still pointer: only
        // a real move selects
        property point last: Qt.point(-1, -1)
        onPositionChanged: event => {
            const now = mapToGlobal(event.x, event.y);
            if (last.x >= 0 && (now.x !== last.x || now.y !== last.y)) {
                tile.pointed();
            }
            last = now;
        }
        onExited: last = Qt.point(-1, -1)
        onClicked: event => event.button === Qt.RightButton ? tile.menuRequested(event.x, event.y) : tile.triggered()
    }
    PC3.ToolTip {
        text: tile.entry.name
        visible: mouse.containsMouse && name.truncated
        delay: Kirigami.Units.toolTipDelay
    }
}

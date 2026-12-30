// The pill of the virtual desktops: a small map of them, where the marker
// glides to the new one, and its name. Same place as the volume pill.
import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.kwin
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.core as PlasmaCore
import "lunaria"

PlasmaCore.Dialog {
    id: view

    property int count: 0
    property int columns: 1
    property int to: 0
    property string name: ""
    property var shownScreen: null
    property rect area: Qt.rect(0, 0, 0, 0)     // without the bar

    location: PlasmaCore.Types.Floating
    flags: Qt.X11BypassWindowManagerHint | Qt.FramelessWindowHint
    outputOnly: true
    visible: false
    x: Math.round(area.x + (area.width - width) / 2)
    y: Math.round(area.y + area.height - height - Kirigami.Units.gridUnit)

    function show(previous, current, screen) {
        // the overview shows the desktops itself; with a desktop per screen,
        // several screens can change at once: the one in use wins
        if (Workspace.isEffectActive("overview") || (visible && screen !== shownScreen && screen !== Workspace.activeScreen)) {
            return;
        }
        const desktops = Workspace.desktops;
        const index = desktops.indexOf(current);
        if (index < 0) {
            return;
        }
        marker.settled = visible;
        count = desktops.length;
        columns = Math.max(1, Workspace.desktopGridWidth);
        if (!visible) {
            to = Math.max(0, previous ? desktops.indexOf(previous) : 0);
        }
        name = current.name;
        area = Workspace.clientArea(KWin.MaximizeArea, screen, current);
        shownScreen = screen;
        visible = true;
        marker.settled = true;
        to = index;
        hideTimer.restart();
    }

    mainItem: Item {
        width: row.width + Kirigami.Units.largeSpacing * 2
        height: Math.max(row.height, Kirigami.Units.gridUnit * 1.4)

        Accessible.role: Accessible.Indicator
        Accessible.name: view.name

        Row {
            id: row
            anchors.centerIn: parent
            spacing: Kirigami.Units.largeSpacing * 1.5

            Item {
                id: map
                anchors.verticalCenter: parent.verticalCenter
                readonly property int gap: 4
                readonly property int cellWidth: Math.round(Kirigami.Units.gridUnit * (view.columns > 8 ? 0.8 : 1.4))
                readonly property int cellHeight: Math.round(cellWidth * 0.62)
                readonly property int rows: Math.ceil(view.count / view.columns)
                width: Math.min(view.count, view.columns) * (cellWidth + gap) - gap
                height: rows * (cellHeight + gap) - gap

                Repeater {
                    model: view.count
                    Rectangle {
                        required property int index
                        x: (index % view.columns) * (map.cellWidth + map.gap)
                        y: Math.floor(index / view.columns) * (map.cellHeight + map.gap)
                        width: map.cellWidth; height: map.cellHeight
                        radius: 4
                        color: Qt.rgba(1, 1, 1, 0.16)
                        border.width: 1
                        border.color: Qt.rgba(1, 1, 1, 0.14)
                    }
                }
                Rectangle {
                    id: marker
                    property bool settled: false
                    x: (view.to % view.columns) * (map.cellWidth + map.gap)
                    y: Math.floor(view.to / view.columns) * (map.cellHeight + map.gap)
                    width: map.cellWidth; height: map.cellHeight
                    radius: 4
                    color: Kirigami.Theme.highlightColor
                    Behavior on x { enabled: marker.settled; NumberAnimation { duration: Theme.durationResize; easing.type: Easing.OutCubic } }
                    Behavior on y { enabled: marker.settled; NumberAnimation { duration: Theme.durationResize; easing.type: Easing.OutCubic } }
                }
            }
            PlasmaComponents.Label {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, Kirigami.Units.gridUnit * 16)
                visible: text !== ""
                text: view.name
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: Theme.glassText
                font.weight: Font.Medium
            }
        }
        Timer {
            id: hideTimer
            interval: 1200
            onTriggered: view.visible = false
        }
    }
}

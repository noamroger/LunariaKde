/*
 * Search results, grouped by kind (apps, settings, files...), with the best
 * match as a larger card. The search field keeps the keyboard focus.
 */
import QtQuick
import org.kde.plasma.components as PC3
import org.kde.kirigami as Kirigami
import "lunaria"

ListView {
    id: results

    property bool querying: false
    property string emptyText
    signal launched(var entry)
    signal menuRequested(var entry, var item, real x, real y)

    function launchCurrent() {
        if (currentItem) {
            launched(currentItem.entry());
        }
    }
    function openMenu() {
        if (currentItem) {
            menuRequested(currentItem.entry(), currentItem.row.body, width / 3, currentItem.row.body.height / 2);
        }
    }
    function move(step) {
        currentIndex = Math.max(0, Math.min(count - 1, currentIndex + step));
    }

    clip: true
    boundsBehavior: Flickable.StopAtBounds
    highlightMoveDuration: 0
    // keep every result, for a steady scroll bar
    cacheBuffer: 10000
    section.property: "group"
    PC3.ScrollBar.vertical: PC3.ScrollBar { }
    // room for the scroll bar next to the results
    readonly property real lineWidth: width - (contentHeight > height ? Math.round(Kirigami.Units.gridUnit * 0.7) : 0)

    // The results come in waves: keep the first one selected until the user moves
    property bool touched: false
    onCountChanged: if (!touched || currentIndex < 0) Qt.callLater(selectFirst)
    function selectFirst() {
        if (!touched || currentIndex < 0) {
            currentIndex = count > 0 ? 0 : -1;
            positionViewAtBeginning();
        }
    }

    delegate: Item {
        id: result
        required property int index
        required property var model
        readonly property alias row: row

        function entry() {
            return { id: String(model.favoriteId || "").replace(/^applications:/, ""), name: model.display,
                     source: results.model, row: index, actions: model.actionList };
        }

        width: results.lineWidth
        // The height depends on the place of the row. A list whose rows change
        // height while it moves them leaves old rows behind: change it right after.
        readonly property real wanted: row.implicitHeight
        onWantedChanged: height > 0 ? Qt.callLater(settle) : settle()
        function settle() { height = wanted; }
        Accessible.role: Accessible.ListItem
        Accessible.name: row.title
        Accessible.description: row.subtitle

        ResultRow {
            id: row
            width: parent.width
            title: result.model.display || ""
            subtitle: result.model.description || ""
            icon: result.model.decoration
            multiLine: result.model.isMultilineText === true
            best: result.index === 0
            current: result.ListView.isCurrentItem
            pressed: mouse.pressed
            header: result.index > 0 && (result.index === 1 || result.ListView.section !== result.ListView.previousSection)
                ? result.ListView.section : ""
        }
        MouseArea {
            id: mouse
            y: row.body.y
            width: parent.width
            height: row.body.height
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            property point last: Qt.point(-1, -1)       // only a real move selects
            onPositionChanged: event => {
                const now = mapToGlobal(event.x, event.y);
                if (last.x >= 0 && (now.x !== last.x || now.y !== last.y)) {
                    results.touched = true;
                    results.currentIndex = result.index;
                }
                last = now;
            }
            onExited: last = Qt.point(-1, -1)
            onClicked: event => {
                if (event.button === Qt.RightButton) {
                    results.touched = true;
                    results.currentIndex = result.index;
                    results.menuRequested(result.entry(), row.body, event.x, event.y);
                } else {
                    results.launched(result.entry());
                }
            }
        }
    }

    PC3.Label {
        parent: results
        anchors.centerIn: parent
        visible: results.count === 0 && !results.querying
        text: results.emptyText
        color: Theme.glassText
        opacity: 0.6
    }
}

/*
 * Apps in sections ("Favorites", "Recent", "All apps"), as a grid or a list.
 * sections: [{ title, entries }], see AppList.qml for the entries.
 * The search field keeps the keyboard focus and calls the move functions.
 */
import QtQuick
import org.kde.plasma.components as PC3
import org.kde.kirigami as Kirigami
import "lunaria"

ListView {
    id: grid

    property var sections: []
    property bool listMode: false
    property int columns: 5
    property int current: -1        // place in the apps of all sections

    readonly property int perRow: listMode ? 1 : columns
    readonly property real gu: Kirigami.Units.gridUnit
    readonly property var lines: {
        const out = [];
        let first = 0;
        for (const section of sections) {
            if (section.title) {
                out.push({ title: section.title, entries: [], first: first });
            }
            for (let i = 0; i < section.entries.length; i += perRow) {
                const entries = section.entries.slice(i, i + perRow);
                out.push({ title: "", entries: entries, first: first });
                first += entries.length;
            }
        }
        return out;
    }
    readonly property int total: lines.length > 0
        ? lines[lines.length - 1].first + lines[lines.length - 1].entries.length : 0

    signal launched(var entry)
    signal menuRequested(var entry, var item, real x, real y)

    function lineOf(place) {
        return lines.findIndex(line => place >= line.first && place < line.first + line.entries.length);
    }
    function entryAt(place) {
        const line = lines[lineOf(place)];
        return line ? line.entries[place - line.first] : null;
    }
    function select(place) {
        current = Math.max(-1, Math.min(place, total - 1));
        const line = lineOf(current);
        // show the title of the section with its first line
        if (line > 0 && lines[line - 1].title) {
            positionViewAtIndex(line - 1, ListView.Contain);
        }
        if (line >= 0) {
            positionViewAtIndex(line, ListView.Contain);
        }
    }
    function reset() {
        current = -1;
        positionViewAtBeginning();
    }
    // up or down by "step" lines, in the same column when it exists
    function moveLines(step) {
        if (total === 0) {
            return;
        }
        if (current < 0) {
            if (step > 0) {
                select(0);
            }
            return;
        }
        const from = lineOf(current);
        const column = current - lines[from].first;
        const direction = step > 0 ? 1 : -1;
        let target = from;
        let left = Math.abs(step);
        for (let i = from + direction; i >= 0 && i < lines.length && left > 0; i += direction) {
            if (lines[i].entries.length > 0) {
                target = i;
                left--;
            }
        }
        if (target === from && step === -1) {
            reset();        // above the first line: back to the search field
            return;
        }
        select(lines[target].first + Math.min(column, lines[target].entries.length - 1));
    }
    function launchCurrent() {
        const entry = entryAt(current);
        if (entry) {
            launched(entry);
        }
    }
    function openMenu() {
        const line = itemAtIndex(lineOf(current));
        const tile = line ? line.tileAt(current - line.modelData.first) : null;
        if (tile) {
            menuRequested(tile.entry, tile, tile.width / 2, tile.height / 2);
        }
    }

    clip: true
    model: lines
    boundsBehavior: Flickable.StopAtBounds
    cacheBuffer: height * 2
    PC3.ScrollBar.vertical: PC3.ScrollBar { }
    // room for the scroll bar next to the apps
    readonly property real lineWidth: width - (contentHeight > height ? Math.round(gu * 0.7) : 0)

    delegate: Item {
        id: line
        required property var modelData
        function tileAt(column) { return tiles.itemAt(column); }

        width: grid.lineWidth
        height: modelData.title ? Math.round(grid.gu * 1.7)
                                : Math.round(grid.gu * (grid.listMode ? 2.4 : 4.7))

        PC3.Label {
            visible: line.modelData.title.length > 0
            anchors.fill: parent
            anchors.leftMargin: Math.round(grid.gu * 0.6)
            bottomPadding: Math.round(grid.gu * 0.25)
            verticalAlignment: Text.AlignBottom
            text: line.modelData.title
            color: Theme.glassText
            opacity: 0.6
            font.pointSize: Kirigami.Theme.smallFont.pointSize
            font.weight: Font.DemiBold
        }
        Row {
            Repeater {
                id: tiles
                model: line.modelData.entries
                delegate: AppTile {
                    required property var modelData
                    required property int index
                    readonly property int place: line.modelData.first + index
                    width: Math.floor(line.width / grid.perRow)
                    height: line.height
                    entry: modelData
                    listMode: grid.listMode
                    current: grid.current === place
                    onPointed: grid.current = place
                    onTriggered: grid.launched(entry)
                    onMenuRequested: (x, y) => {
                        grid.current = place;
                        grid.menuRequested(entry, this, x, y);
                    }
                }
            }
        }
    }
}

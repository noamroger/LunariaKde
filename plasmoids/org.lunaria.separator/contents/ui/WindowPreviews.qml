// The previews of the task bar, arranged as in LunariaOS: a large picture of
// the window first, its title and close button below, round corners.
//
// Since Plasma 6.6 the task manager is compiled: its files cannot be patched.
// So this finds the task manager of the bar and rearranges each preview when
// Plasma creates it. Everything Plasma puts there keeps working (music and
// volume controls, groups, middle click...). What is not recognized, on another
// Plasma version, is left as it is.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Item {
    id: previews
    visible: false

    property Item manager: null         // main.qml of the task manager
    readonly property var preview: manager?.toolTipAreaItem?.mainItem ?? null
    property Item group: null           // holds the previews of a group of windows

    readonly property int pictureHeight: Math.round(Kirigami.Units.gridUnit * 9.5)
    property Component corners: Qt.createComponent("RoundPicture.qml")

    // ------------------------------------------------- the task manager
    function find(item, depth) {
        if (item.toolTipAreaItem !== undefined && item.tasksModel !== undefined) {
            return item;
        }
        for (let i = 0; depth > 0 && i < item.children.length; ++i) {
            const found = find(item.children[i], depth - 1);
            if (found) {
                return found;
            }
        }
        return null;
    }
    Timer {     // the widgets of the bar are created one after the other
        property int tries: 0
        running: previews.manager === null && tries < 30
        repeat: true
        interval: 1000
        onTriggered: {
            ++tries;
            let root = previews;
            while (root.parent) {
                root = root.parent;
            }
            previews.manager = previews.find(root, 14);
        }
    }

    // ------------------------------------------------- its previews
    onPreviewChanged: arrange()
    Connections {
        target: previews.preview
        ignoreUnknownSignals: true
        function onItemChanged() { previews.arrange(); }
    }
    Connections {
        target: previews.group
        ignoreUnknownSignals: true
        function onChildrenChanged() { Qt.callLater(previews.arrange); }
    }

    function isPreview(item) {
        return item && item.submodelIndex !== undefined && item.title !== undefined;
    }
    function arrange() {
        const item = preview?.item ?? null;
        try {
            if (isPreview(item)) {
                group = null;
                dress(item);
                return;
            }
            group = item?.contentItem?.contentItem ?? null;     // scroll view, list, its content
            for (const child of group?.children ?? []) {
                if (isPreview(child)) {
                    dress(child);
                }
            }
        } catch (error) {
            console.warn("Lunaria window previews:", error);
        }
    }

    function dress(item) {
        const parts = Array.from(item.children);
        const at = parts.findIndex(part => "winId" in part);
        // the title still comes first: this preview is not arranged yet
        if (at !== 1 || !(parts[0] instanceof Item) || parts[0] instanceof Loader) {
            return;
        }
        const title = parts[0], picture = parts[at];
        title.parent = null;
        title.parent = item;        // back at the end of the column
        picture.Layout.preferredHeight = pictureHeight;
        if (corners.status === Component.Ready) {
            for (const part of Array.from(picture.children)) {
                if (part instanceof Loader) {
                    corners.createObject(picture, { target: part });
                }
            }
        }
    }
}

/*
 * A result of KRunner, drawn like those of the Index launcher.
 *
 * Replaces the file of the same name in Plasma's org.kde.milou module and keeps
 * its interface: ResultsView.qml and KRunner's own window (for the history) use
 * it. That interface changed in Plasma 6.6: lunaria-krunner.sh keeps the lines
 * marked "6.6+" or those marked "6.0-6.5".
 */
import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3
import org.kde.milou as Milou
import "lunaria"

PlasmaComponents3.ItemDelegate {
    id: resultDelegate

    required property int index                 // 6.6+
    required property var model                 // 6.6+
    required property var actions               // 6.6+
    readonly property var buttons: actions      // 6.6+
    property string displayText: model.display  // 6.6+
    property var additionalActions: typeof actions !== "undefined" ? actions : []   // 6.0-6.5
    readonly property var buttons: additionalActions                                // 6.0-6.5
    readonly property QtObject theModel: model                                      // 6.0-6.5
    readonly property string displayText: String(typeof modelData !== "undefined" ? modelData : model.display)  // 6.0-6.5

    property bool reversed: false
    property int categoryWidth: 0
    property int activeAction: -1
    readonly property int place: index
    readonly property bool isCurrent: ListView.isCurrentItem
    readonly property bool sectionHasChanged: (reversed && ListView.section != ListView.nextSection)
                                           || (!reversed && ListView.section != ListView.previousSection)
    // the history has no sections, and no best match
    readonly property bool best: index === 0 && !reversed && ListView.section !== ""
    property string typeText: sectionHasChanged || (index === 1 && !reversed) ? ListView.section : ""

    Accessible.role: Accessible.ListItem
    Accessible.name: displayText
    Accessible.description: [row.subtitle, ListView.section].filter(text => text).join(", ")

    onIsCurrentChanged: if (!isCurrent) activeAction = -1

    function activateNextAction() {
        if (activeAction === buttonRepeater.count - 1) {
            return false;
        }
        ++activeAction;
        return true;
    }
    function activatePreviousAction() {
        if (activeAction < 0) {
            return false;
        }
        --activeAction;
        return true;
    }
    function activateLastAction() {
        activeAction = buttonRepeater.count - 1;
    }

    onClicked: {
        ListView.view.currentIndex = place;
        ListView.view.runCurrentIndex();
    }
    // The row draws its own highlight, without the title of the group. The list
    // of the history is out of reach of LunariaSearchBar.qml. Later, because a
    // list that is being filled must not change.
    Component.onCompleted: {
        const view = ListView.view;
        if (view && view.highlight) {
            Qt.callLater(() => { view.highlight = null; });
        }
    }

    // The height depends on the place of the row. A list whose rows change height
    // while it moves them leaves old rows behind: change it right after.
    implicitHeight: row.implicitHeight + topPadding
    height: 0
    onImplicitHeightChanged: height > 0 ? Qt.callLater(settle) : settle()
    function settle() { height = implicitHeight; }
    padding: 0
    topPadding: index === 0 ? Kirigami.Units.smallSpacing : 0
    bottomPadding: 0
    leftPadding: 0
    rightPadding: 0
    hoverEnabled: true
    background: null
    down: tapHandler.pressed

    HoverHandler {
        // KRunner can open under a still pointer: only a real move selects
        property point last: Qt.point(-1, -1)
        onHoveredChanged: last = Qt.point(-1, -1)
        onPointChanged: {
            const now = resultDelegate.mapToGlobal(point.position.x, point.position.y);
            if (hovered && last.x >= 0 && (now.x !== last.x || now.y !== last.y)) {
                resultDelegate.ListView.view.currentIndex = resultDelegate.place;
            }
            last = now;
        }
    }

    contentItem: ResultRow {
        id: row
        title: resultDelegate.displayText
        subtitle: String(model.subtext || "")
        icon: model.decoration || "view-history"
        multiLine: model.multiLine === true
        header: resultDelegate.best ? "" : resultDelegate.typeText
        best: resultDelegate.best
        current: resultDelegate.isCurrent
        pressed: resultDelegate.down

        // a DragHandler blocks the clicks of an ItemDelegate (QTBUG-63395)
        TapHandler {
            id: tapHandler
            onTapped: resultDelegate.clicked()
        }
        DragHandler {
            id: dragHandler
            target: null
            grabPermissions: PointerHandler.TakeOverForbidden
            onActiveChanged: {
                if (!active) {
                    dragHelper.Drag.active = false;
                    return;
                }
                row.iconItem.grabToImage(result => {
                    const results = resultDelegate.ListView.view.model;
                    const mimeData = results.getMimeData ? results.getMimeData(results.index(resultDelegate.place, 0)) : null;
                    if (mimeData) {
                        dragHelper.Drag.imageSource = result.url;
                        dragHelper.Drag.mimeData = Milou.MouseHelper.generateMimeDataMap(mimeData);
                        dragHelper.Drag.active = dragHandler.active;
                    }
                });
            }
        }

        Repeater {
            id: buttonRepeater
            model: resultDelegate.buttons
            PlasmaComponents3.ToolButton {
                id: button
                required property int index
                required property var modelData
                visible: resultDelegate.isCurrent
                width: Math.round(row.gu * 1.6)
                height: width
                checkable: checked
                checked: resultDelegate.activeAction === index
                focus: checked
                Accessible.name: modelData.text || ""
                onClicked: resultDelegate.ListView.view.runAction(index)

                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: Kirigami.Units.iconSizes.small
                    height: width
                    source: button.modelData.iconSource || ""
                }
                PlasmaComponents3.ToolTip {
                    text: button.index === 0
                        ? i18ndc("milou", "placeholder is action e.g. run in terminal, in parenthesis is shortcut", "%1 (Shift+Return)", button.modelData.text || "")
                        : button.modelData.text || ""
                }
            }
        }
    }
}

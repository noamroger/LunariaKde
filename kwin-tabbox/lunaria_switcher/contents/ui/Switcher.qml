// Alt+Tab: one card per window, all on the glass of the Lunaria popups. The
// cards are as wide as the shape of their window asks for, in rows of the same
// height, as large as the screen allows.
import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.core as PlasmaCore
import "lunaria"
import "layout.js" as Layout

PlasmaCore.Dialog {
    id: view
    required property QtObject switcher

    readonly property rect area: switcher.screenGeometry
    readonly property bool x11: Qt.platform.pluginName === "xcb"

    location: PlasmaCore.Types.Floating
    flags: (x11 ? Qt.Popup : Qt.ToolTip) | Qt.X11BypassWindowManagerHint
    x: Math.round(area.x + (area.width - width) / 2)
    y: Math.round(area.y + (area.height - height) / 2)
    visible: true

    mainItem: FocusScope {
        id: stage
        focus: true

        readonly property int unit: Kirigami.Units.gridUnit
        readonly property int pad: Math.round(unit * 0.5)          // around the thumbnail, inside a card
        readonly property int gap: Math.round(unit * 0.25)         // between two cards
        readonly property int captionHeight: Math.round(unit * 2)
        readonly property real maxWidth: view.area.width * 0.88
        readonly property real maxHeight: view.area.height * 0.78

        // the shape (width / height) of each window; each card reports its own
        property var shapes: []
        function setShape(index, shape) {
            if (shapes[index] !== shape) {
                const next = shapes.slice();
                next[index] = shape;
                shapes = next;
            }
        }
        readonly property var plan: Layout.plan(shapes.slice(0, cards.count), {
            maxWidth: maxWidth,
            maxHeight: maxHeight,
            largest: Math.round(Math.max(unit * 10, view.area.height * 0.25)),
            smallest: unit * 6,
            extraWidth: pad * 2,
            extraHeight: pad * 2 + captionHeight,
            gap: gap
        })
        readonly property int currentIndex: view.switcher.currentIndex
        readonly property var currentCard: plan.cards[currentIndex] ?? null

        width: cards.count > 0 ? Math.min(plan.width, maxWidth) : unit * 18
        height: cards.count > 0 ? Math.min(plan.height, maxHeight) : unit * 9

        function reveal() {
            const c = currentCard;
            if (!c || flick.contentHeight <= flick.height) {
                return;
            }
            if (c.y < flick.contentY) {
                flick.contentY = c.y;
            } else if (c.y + c.height > flick.contentY + flick.height) {
                flick.contentY = c.y + c.height - flick.height;
            }
        }
        onCurrentCardChanged: reveal()

        function step(by) {
            if (cards.count > 0) {
                view.switcher.currentIndex = (currentIndex + by + cards.count) % cards.count;
            }
        }
        Keys.onLeftPressed: step(-1)
        Keys.onRightPressed: step(1)
        Keys.onUpPressed: view.switcher.currentIndex = Layout.neighbour(plan, currentIndex, -1)
        Keys.onDownPressed: view.switcher.currentIndex = Layout.neighbour(plan, currentIndex, 1)

        Flickable {
            id: flick
            anchors.fill: parent
            contentWidth: width
            contentHeight: stage.plan.height
            clip: contentHeight > height
            interactive: contentHeight > height
            boundsBehavior: Flickable.StopAtBounds

            Rectangle {     // the selection: one frame that glides from card to card
                id: frame
                readonly property var card: stage.currentCard
                property bool settled: false
                visible: card !== null
                x: card?.x ?? 0
                y: card?.y ?? 0
                width: card?.width ?? 0
                height: card?.height ?? 0
                radius: Theme.radiusPopup - Theme.popupRim + 4
                color: Qt.rgba(1, 1, 1, 0.14)
                border.width: 2
                border.color: Kirigami.Theme.highlightColor
                Behavior on x { enabled: frame.settled; Glide {} }
                Behavior on y { enabled: frame.settled; Glide {} }
                Behavior on width { enabled: frame.settled; Glide {} }
                Behavior on height { enabled: frame.settled; Glide {} }
            }

            Repeater {
                id: cards
                model: view.switcher.model
                delegate: WindowCard {
                    readonly property var place: stage.plan.cards[index] ?? null
                    x: place?.x ?? 0
                    y: place?.y ?? 0
                    width: place?.width ?? 0
                    height: place?.height ?? 0
                    pad: stage.pad
                    captionHeight: stage.captionHeight
                    current: index === stage.currentIndex
                    closeable: model.closeable === true && typeof view.switcher.model.close === "function"
                    screenSize: Qt.size(view.area.width, view.area.height)
                    onShapeChanged: stage.setShape(index, shape)
                    Component.onCompleted: stage.setShape(index, shape)
                    onActivated: view.switcher.model.activate(index)
                    onClosed: view.switcher.model.close(index)
                }
            }
        }

        Column {
            anchors.centerIn: parent
            visible: cards.count === 0
            spacing: Kirigami.Units.largeSpacing
            Kirigami.Icon {
                anchors.horizontalCenter: parent.horizontalCenter
                width: Kirigami.Units.iconSizes.large; height: width
                source: "edit-none"
                color: Theme.glassText
                opacity: 0.6
            }
            PlasmaComponents.Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: i18ndc(view.x11 ? "kwin_x11" : "kwin", "@info:placeholder no entries in the task switcher", "No open windows")
                textFormat: Text.PlainText
                color: Theme.glassText
            }
        }

        Timer {     // the first frame shows the selection in place, without a glide
            running: true
            interval: 60
            onTriggered: frame.settled = true
        }
    }

    component Glide: NumberAnimation { duration: Theme.durationHover; easing.type: Easing.OutCubic }

    // stock switcher, 6.8: without it a graphics reset would stop KWin
    onSceneGraphError: () => {}
}

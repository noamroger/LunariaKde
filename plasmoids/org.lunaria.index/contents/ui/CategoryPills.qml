// The category pills ("All apps", "Productivity", "Games"...). With the
// keyboard: Tab to reach them, then left and right. When they do not all fit,
// the row scrolls and fades out on the side where there are more.
import QtQuick
import QtQuick.Effects
import org.kde.plasma.components as PC3
import org.kde.kirigami as Kirigami
import "lunaria"

ListView {
    id: pills

    property int selected: 0
    signal chosen(int index)

    readonly property real gu: Kirigami.Units.gridUnit

    implicitHeight: Math.round(gu * 1.6)
    orientation: ListView.Horizontal
    spacing: Math.round(gu * 0.35)
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    activeFocusOnTab: true
    Accessible.role: Accessible.PageTabList
    Keys.onLeftPressed: if (selected > 0) chosen(selected - 1)
    Keys.onRightPressed: if (selected < count - 1) chosen(selected + 1)

    // Width of the fade, and how much there is to see beyond each side
    readonly property real fade: gu * 1.8
    readonly property real maxX: Math.max(0, contentWidth - width)
    readonly property real before: Math.max(0, contentX - originX)
    readonly property real after: Math.max(0, maxX - before)
    // every pill exists, so that the width of the row is exact
    cacheBuffer: 10000

    function scrollTo(x, animated) {
        const target = originX + Math.max(0, Math.min(maxX, x));
        slide.stop();
        if (animated && !Theme.reducedMotion) {
            slide.to = target;
            slide.start();
        } else {
            contentX = target;
        }
    }
    // The selected pill stays out of the fade
    function reveal(animated) {
        const pill = itemAtIndex(selected);
        if (!pill) return;
        const left = pill.x - originX - fade, right = pill.x - originX + pill.width + fade - width;
        const from = slide.running ? slide.to - originX : before;
        if (left < from) scrollTo(left, animated);
        else if (right > from) scrollTo(right, animated);
    }
    onSelectedChanged: reveal(true)
    onWidthChanged: reveal(false)
    onMovementStarted: slide.stop()

    NumberAnimation {
        id: slide
        target: pills
        property: "contentX"
        duration: Theme.durationResize
        easing.type: Easing.OutCubic
    }

    // Software rendering draws no effects: the row would disappear
    layer.enabled: maxX > 1 && GraphicsInfo.api !== GraphicsInfo.Software
    layer.effect: MultiEffect {
        maskEnabled: true
        // these two values let the whole range of the gradient through
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1
        maskSource: mask
    }
    Item {
        id: mask
        parent: pills
        width: pills.width
        height: pills.height
        visible: false
        layer.enabled: pills.layer.enabled
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Horizontal
                // the fade grows with what is hidden, nothing appears at once
                GradientStop { position: 0; color: Qt.rgba(0, 0, 0, 1 - Math.min(1, pills.before / pills.fade)) }
                GradientStop { position: Math.min(0.5, pills.fade / Math.max(1, pills.width)); color: "black" }
                GradientStop { position: 1 - Math.min(0.5, pills.fade / Math.max(1, pills.width)); color: "black" }
                GradientStop { position: 1; color: Qt.rgba(0, 0, 0, 1 - Math.min(1, pills.after / pills.fade)) }
            }
        }
    }

    delegate: Rectangle {
        id: pill
        required property int index
        required property string modelData
        readonly property bool selected: pills.selected === index

        Accessible.role: Accessible.PageTab
        Accessible.name: modelData
        Accessible.onPressAction: pills.chosen(index)

        height: pills.height
        width: label.implicitWidth + Math.round(pills.gu * 1.1)
        radius: height / 2
        // LunariaOS: the selected pill is white with dark text, the others
        // light grey glass with a thin rim
        color: selected ? "#FFFFFF" : Qt.rgba(1, 1, 1, mouse.containsMouse ? 0.26 : 0.18)
        border.width: selected && pills.activeFocus ? 2 : 1
        border.color: selected && pills.activeFocus ? Theme.accentHover : Qt.rgba(1, 1, 1, selected ? 0.9 : 0.28)
        Behavior on color { ColorAnimation { duration: Theme.durationHover; easing.type: Easing.OutCubic } }

        PC3.Label {
            id: label
            anchors.centerIn: parent
            text: pill.modelData
            font: Kirigami.Theme.smallFont
            color: pill.selected ? Theme.ink : Theme.glassText
        }
        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            onClicked: pills.chosen(pill.index)
        }
    }

    WheelHandler {
        orientation: Qt.Vertical
        onWheel: event => {
            // a touchpad sends many small steps, a wheel big ones
            const animated = Math.abs(event.angleDelta.y) >= 120;
            const from = slide.running ? slide.to - pills.originX : pills.before;
            pills.scrollTo(from - event.angleDelta.y, animated);
        }
    }
}

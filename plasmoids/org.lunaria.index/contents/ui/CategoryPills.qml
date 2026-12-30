// The category pills ("All apps", "Productivity", "Games"...). With the
// keyboard: Tab to reach them, then left and right.
import QtQuick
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
    onSelectedChanged: positionViewAtIndex(selected, ListView.Contain)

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
            pills.contentX = Math.max(0, Math.min(pills.contentWidth - pills.width, pills.contentX - event.angleDelta.y));
        }
    }
}

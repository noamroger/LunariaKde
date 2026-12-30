// The plain list shown when Switcher.qml does not work on this Plasma version.
// Qt only: nothing of Plasma or KDE here.
import QtQuick
import QtQuick.Window

Window {
    id: view
    required property QtObject switcher

    readonly property color accent: "#4781FF"   // rewritten by Lunaria Settings
    readonly property int rowHeight: 40
    readonly property rect area: switcher.screenGeometry
    flags: Qt.ToolTip | Qt.FramelessWindowHint | Qt.X11BypassWindowManagerHint
    color: "#0E1923"
    width: Math.round(Math.min(area.width * 0.6, 560))
    height: Math.min(area.height * 0.8, Math.max(1, list.count) * rowHeight + 16)
    x: Math.round(area.x + (area.width - width) / 2)
    y: Math.round(area.y + (area.height - height) / 2)
    visible: true

    ListView {
        id: list
        anchors.fill: parent
        anchors.margins: 8
        clip: true
        focus: true
        model: view.switcher.model
        currentIndex: view.switcher.currentIndex
        highlightMoveDuration: 0
        highlightResizeDuration: 0
        highlight: Rectangle { radius: 10; color: view.accent }
        delegate: Text {
            required property int index
            required property var model
            width: ListView.view.width
            height: view.rowHeight
            leftPadding: 14
            rightPadding: 14
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: model.caption
            color: "white"
            font.pixelSize: 15
            TapHandler { onTapped: view.switcher.model.activate(parent.index) }
        }
        Keys.onUpPressed: view.switcher.currentIndex = (currentIndex + count - 1) % count
        Keys.onDownPressed: view.switcher.currentIndex = (currentIndex + 1) % count
    }
}

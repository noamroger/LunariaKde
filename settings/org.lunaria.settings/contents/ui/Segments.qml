// A choice between a few words, in one pill. options: [{ value, text }]
import QtQuick
import org.kde.kirigami as Kirigami
import "lunaria"

Rectangle {
    id: control
    required property var look
    property var options: []
    property string value: ""
    property string label: ""
    signal picked(string value)
    readonly property int index: options.findIndex(o => o.value === value)
    readonly property real cell: metrics.widest + Kirigami.Units.largeSpacing * 3
    function step(by) { picked(options[Math.max(0, Math.min(options.length - 1, index + by))].value); }

    implicitWidth: cell * options.length + 6
    implicitHeight: 34
    radius: height / 2
    color: look.groove
    opacity: enabled ? 1 : 0.4
    activeFocusOnTab: true
    Accessible.role: Accessible.PageTabList
    Accessible.name: label
    Keys.onLeftPressed: step(-1)
    Keys.onRightPressed: step(1)
    FocusRing { look: control.look; target: control }

    Rectangle {
        visible: control.index >= 0
        x: 3 + Math.max(0, control.index) * control.cell
        y: 3
        width: control.cell
        height: parent.height - 6
        radius: height / 2
        color: control.look.raised
        border.width: 1
        border.color: control.look.line
        Behavior on x { NumberAnimation { duration: Theme.durationResize; easing.type: Easing.OutCubic } }
    }
    Row {
        id: metrics
        x: 3
        readonly property real widest: {
            let w = 0;
            for (let i = 0; i < repeater.count; i++) w = Math.max(w, repeater.itemAt(i) ? repeater.itemAt(i).textWidth : 0);
            return w;
        }
        Repeater {
            id: repeater
            model: control.options
            Item {
                required property var modelData
                readonly property real textWidth: word.implicitWidth
                width: control.cell
                height: control.height
                Accessible.role: Accessible.RadioButton
                Accessible.name: modelData.text
                Accessible.checked: modelData.value === control.value
                Accessible.onPressAction: control.picked(modelData.value)
                Text {
                    id: word
                    anchors.centerIn: parent
                    text: modelData.text
                    color: modelData.value === control.value ? control.look.text : control.look.muted
                    font.pointSize: Kirigami.Theme.defaultFont.pointSize
                    font.weight: Font.Medium
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (modelData.value !== control.value) control.picked(modelData.value)
                }
            }
        }
    }
}

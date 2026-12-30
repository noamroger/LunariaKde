// The timer: choose a length, then watch it run. See timer/TimerStore.qml.
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import "format.js" as Format
import "lunaria"
import "timer"

Section {
    id: card
    property var clock
    readonly property real gu: Kirigami.Units.gridUnit

    // ------------------------------------------------------ choose a length
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: card.gu * 0.7
        spacing: card.gu * 0.4
        visible: !TimerStore.active

        RowLayout {
            Layout.fillWidth: true
            spacing: card.gu * 0.5
            readonly property int step: TimerStore.duration >= 3600000 ? 15 * 60000 : TimerStore.duration >= 600000 ? 5 * 60000 : 60000
            function less() {
                // back from 10 min goes to 9, back from 1 h to 55
                const d = TimerStore.duration;
                TimerStore.setDuration(d - (d > 3600000 ? 15 : d > 600000 ? 5 : 1) * 60000);
            }
            id: chooser
            IconButton { icon: "list-remove-symbolic"; label: i18n("Shorter"); onClicked: chooser.less() }
            PlasmaComponents.Label {
                Layout.preferredWidth: card.gu * 5.2
                horizontalAlignment: Text.AlignHCenter
                text: Format.countdown(TimerStore.duration)
                color: Theme.glassText
                font.pixelSize: card.gu * 1.7
                font.weight: Font.DemiBold
                font.features: ({ "tnum": 1 })
                WheelHandler { onWheel: (e) => e.angleDelta.y > 0 ? TimerStore.setDuration(TimerStore.duration + chooser.step) : chooser.less() }
            }
            IconButton { icon: "list-add-symbolic"; label: i18n("Longer"); onClicked: TimerStore.setDuration(TimerStore.duration + chooser.step) }
            Item { Layout.fillWidth: true }
            IconButton {
                icon: "media-playback-start-symbolic"
                label: i18n("Start the timer")
                filled: true
                size: card.gu * 2.2
                onClicked: TimerStore.start()
            }
        }
        RowLayout {
            Layout.fillWidth: true
            spacing: card.gu * 0.3
            Repeater {
                model: [1, 5, 10, 15, 30, 60]
                Chip {
                    required property int modelData
                    Layout.fillWidth: true
                    implicitWidth: card.gu * (modelData < 10 ? 2.4 : modelData < 60 ? 2.75 : 1.8)
                    text: modelData < 60 ? i18n("%1 min", modelData) : i18n("1 h")
                    checked: TimerStore.duration === modelData * 60000
                    onClicked: TimerStore.setDuration(modelData * 60000)
                }
            }
        }
    }

    // ---------------------------------------------------------- it is running
    RowLayout {
        anchors.fill: parent
        anchors.margins: card.gu * 0.5
        anchors.leftMargin: card.gu * 0.7
        spacing: card.gu * 0.8
        visible: TimerStore.active

        Item {
            id: ring
            Layout.preferredWidth: card.gu * 4.6
            Layout.preferredHeight: Layout.preferredWidth
            property real ratio: TimerStore.duration > 0 ? Math.min(1, TimerStore.remaining / TimerStore.duration) : 0
            Behavior on ratio { NumberAnimation { duration: Theme.durationReveal; easing.type: Easing.OutCubic } }
            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: Qt.rgba(1, 1, 1, 0.14); strokeWidth: 5; fillColor: "transparent"
                    PathAngleArc { centerX: ring.width / 2; centerY: ring.height / 2; radiusX: ring.width / 2 - 4; radiusY: radiusX; startAngle: 0; sweepAngle: 360 }
                }
                ShapePath {
                    strokeColor: TimerStore.phase === "paused" ? Qt.rgba(1, 1, 1, 0.5) : Theme.accent
                    strokeWidth: 5; fillColor: "transparent"; capStyle: ShapePath.RoundCap
                    PathAngleArc { centerX: ring.width / 2; centerY: ring.height / 2; radiusX: ring.width / 2 - 4; radiusY: radiusX; startAngle: -90; sweepAngle: 360 * ring.ratio }
                }
            }
            Kirigami.Icon {
                anchors.centerIn: parent
                width: card.gu * 1.6; height: width
                source: "chronometer-symbolic"
                color: Theme.glassText
                isMask: true
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            PlasmaComponents.Label {
                text: TimerStore.text
                color: Theme.glassText
                font.pixelSize: card.gu * 1.9
                font.weight: Font.DemiBold
                font.features: ({ "tnum": 1 })
            }
            PlasmaComponents.Label {
                Layout.fillWidth: true
                text: TimerStore.phase === "running" ? i18n("Until %1", card.clock.timeText(new Date(TimerStore.end)))
                    : TimerStore.phase === "paused" ? i18n("Paused") : i18n("Time's up")
                color: Theme.glassText
                opacity: 0.7
                elide: Text.ElideRight
                font.pointSize: Kirigami.Theme.smallFont.pointSize * 1.05
            }
            RowLayout {
                Layout.topMargin: card.gu * 0.3
                spacing: card.gu * 0.3
                IconButton {
                    visible: TimerStore.phase !== "done"
                    filled: true
                    icon: TimerStore.phase === "running" ? "media-playback-pause-symbolic" : "media-playback-start-symbolic"
                    label: TimerStore.phase === "running" ? i18n("Pause") : i18n("Resume")
                    onClicked: TimerStore.phase === "running" ? TimerStore.pause() : TimerStore.resume()
                }
                Chip {
                    implicitHeight: card.gu * 1.7
                    text: i18n("+1 min")
                    onClicked: TimerStore.add(60000)
                }
                IconButton { icon: "window-close-symbolic"; label: i18n("Stop the timer"); onClicked: TimerStore.stop() }
            }
        }
    }
}

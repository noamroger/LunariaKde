// The timer pill of the bar. The Activity Bar loads this file and shows it
// while "active" is true; a click opens the panel of the clock.
import QtQuick
import QtQuick.Window
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import "../lunaria"

Item {
    id: bar
    readonly property bool active: TimerStore.active
    readonly property bool done: TimerStore.phase === "done"
    TimerWords { }
    implicitWidth: pill.implicitWidth
    implicitHeight: Kirigami.Units.gridUnit * 1.6

    // filled, unlike the other pills: something is running
    Rectangle {
        anchors.fill: pill
        radius: height / 2
        color: pill.tint
        opacity: 0.5 * pill.opacity
        scale: pill.scale
    }
    Pill {
        id: pill
        anchors.fill: parent
        tint: bar.done ? Theme.negative : Theme.accent
        active: true
        Accessible.role: Accessible.Button
        Accessible.name: i18n("Timer: %1", TimerStore.text)
        onClicked: {
            if (bar.done) TimerStore.stop();
            else TimerStore.toggleClock(bar.Screen.name);
        }

        Kirigami.Icon {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.round(bar.height * 0.62); height: width
            source: TimerStore.phase === "paused" ? "media-playback-pause-symbolic" : "chronometer-symbolic"
            color: "white"
            isMask: true
        }
        PlasmaComponents.Label {
            anchors.verticalCenter: parent.verticalCenter
            text: TimerStore.text
            color: "white"
            font.weight: Font.Medium
            font.pointSize: Math.max(Kirigami.Theme.smallFont.pointSize, Kirigami.Theme.defaultFont.pointSize * 0.95)
            font.features: ({ "tnum": 1 })
        }
        SequentialAnimation on opacity {
            running: bar.done && !Theme.still
            loops: Animation.Infinite
            onRunningChanged: if (!running) pill.opacity = 1
            NumberAnimation { to: 0.45; duration: Theme.durationScene; easing.type: Easing.OutCubic }
            NumberAnimation { to: 1; duration: Theme.durationScene; easing.type: Easing.OutCubic }
        }
    }
}

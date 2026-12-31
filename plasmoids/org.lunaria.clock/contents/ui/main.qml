// Lunaria Clock: date and time in the bar and, on click, a glass panel with
// the calendar and its events, the weather, a timer and world clocks.
// The timer itself lives in timer/, shared with the Activity Bar.
import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami
import "format.js" as Format
import "lunaria"
import "timer"

PlasmoidItem {
    id: root

    readonly property var conf: Plasmoid.configuration
    readonly property var now: local.dateTime
    readonly property string systemZone: local.timeZone
    readonly property string timeFormat: Format.timeFormat(Qt.locale(), Locale.ShortFormat, conf.hourFormat, false)
    readonly property string barFormat: Format.timeFormat(Qt.locale(), Locale.ShortFormat, conf.hourFormat, conf.showSeconds)
    function timeText(date) { return Qt.locale().toString(date, timeFormat); }
    function openSettings() { Plasmoid.internalAction("configure").trigger(); }

    ClockSource { id: local; seconds: root.conf.showSeconds }

    readonly property var zones: conf.timeZones.filter((z) => z !== "" && z !== "Local")
    function addZone(zone) {
        if (zones.indexOf(zone) < 0) conf.timeZones = zones.concat([zone]);
    }
    function removeZone(zone) { conf.timeZones = zones.filter((z) => z !== zone); }

    TimerWords { }

    // the pill of the timer opens the clock of its own screen
    property string screenName: ""
    Component.onCompleted: TimerStore.addClock(root)
    Component.onDestruction: TimerStore.removeClock(root)

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    Plasmoid.icon: "preferences-system-time"
    preferredRepresentation: compactRepresentation
    toolTipMainText: Qt.locale().toString(now, Qt.locale().dateFormat(Locale.LongFormat))
    toolTipSubText: timeText(now)

    compactRepresentation: MouseArea {
        id: compact
        readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
        readonly property real gap: Kirigami.Units.smallSpacing * 1.5
        property bool wasOpen: false
        hoverEnabled: true
        Layout.minimumWidth: vertical ? 0 : row.implicitWidth + gap * 2
        Layout.preferredWidth: Layout.minimumWidth
        Layout.minimumHeight: vertical ? row.implicitHeight + gap * 2 : 0
        Layout.preferredHeight: Layout.minimumHeight
        Accessible.role: Accessible.Button
        Accessible.name: root.toolTipSubText + ", " + root.toolTipMainText
        Accessible.onPressAction: root.expanded = !root.expanded
        // the press closes an open panel: do not let the click open it again
        onPressed: wasOpen = root.expanded
        onClicked: root.expanded = !wasOpen
        readonly property string screenName: Screen.name
        onScreenNameChanged: root.screenName = screenName
        Component.onCompleted: root.screenName = screenName

        component BarText: PlasmaComponents.Label {
            color: Theme.glassText
            textFormat: Text.PlainText
            font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.1
            font.weight: Font.Medium
            fontSizeMode: compact.vertical ? Text.HorizontalFit : Text.FixedSize
            minimumPointSize: 6
            horizontalAlignment: Text.AlignHCenter
            width: compact.vertical ? compact.width - 4 : implicitWidth
        }
        OwnHighlight { expanded: root.expanded }
        // the same pill as in the Activity Bar, around the text
        Rectangle {
            anchors.centerIn: parent
            width: compact.vertical ? parent.width : row.implicitWidth + Kirigami.Units.smallSpacing * 5
            height: compact.vertical ? parent.height
                : Math.round(Math.max(Kirigami.Units.gridUnit * 1.3, Math.min(parent.height * 0.64, Kirigami.Units.gridUnit * 1.7)))
            radius: compact.vertical ? Theme.radiusItem : height / 2
            color: Qt.rgba(1, 1, 1, compact.containsMouse || root.expanded ? 0.14 : 0)
            Behavior on color { ColorAnimation { duration: Theme.durationHover } }
        }
        Grid {
            id: row
            anchors.centerIn: parent
            columns: compact.vertical ? 1 : 2
            columnSpacing: Kirigami.Units.smallSpacing * 1.5
            BarText {
                visible: root.conf.showDate
                text: Qt.locale().toString(root.now, root.conf.dateFormat)
            }
            BarText {
                text: Qt.locale().toString(root.now, root.barFormat)
                font.features: ({ "tnum": 1 })
            }
        }
    }

    fullRepresentation: ClockView {
        clock: root
        Layout.preferredWidth: Kirigami.Units.gridUnit * 40
        Layout.preferredHeight: Kirigami.Units.gridUnit * 30
        Layout.minimumWidth: Layout.preferredWidth
        Layout.minimumHeight: Layout.preferredHeight
        Layout.maximumWidth: Layout.preferredWidth
        Layout.maximumHeight: Layout.preferredHeight
    }
}

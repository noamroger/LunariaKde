// Calendar month and the events of the chosen day. The days and events come
// from Plasma's calendar, so its add-ons work here: holidays, and the events
// of Merkuro and Kontact when kdepim-addons is installed.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.workspace.calendar as PlasmaCalendar
import "lunaria"

Section {
    id: card
    property var clock
    readonly property var conf: clock.conf
    readonly property real gu: Kirigami.Units.gridUnit

    property date selected: new Date()
    property var events: []
    function same(a, b) { return a.toDateString() === b.toDateString(); }
    function select(date) {
        selected = date;
        if (date.getMonth() !== month.displayedDate.getMonth() || date.getFullYear() !== month.displayedDate.getFullYear()) {
            turn(date > month.displayedDate ? 1 : -1, () => month.displayedDate = date);
        }
        loadEvents();
    }
    function loadEvents() { events = month.daysModel.eventsForDate(selected); }
    function today() {
        const now = clock.now;
        select(new Date(now.getFullYear(), now.getMonth(), now.getDate()));
    }
    function move(days) {
        select(new Date(selected.getFullYear(), selected.getMonth(), selected.getDate() + days));
    }
    function moveMonth(months) {
        const last = new Date(selected.getFullYear(), selected.getMonth() + months + 1, 0).getDate();
        select(new Date(selected.getFullYear(), selected.getMonth() + months, Math.min(selected.getDate(), last)));
    }
    // changes the month with a short slide in the direction of time
    function turn(direction, change) {
        change();
        slide.direction = direction;
        slide.restart();
    }
    ParallelAnimation {
        id: slide
        property int direction: 1
        NumberAnimation { target: shift; property: "x"; from: slide.direction * card.gu * 1.5; to: 0; duration: Theme.durationResize; easing.type: Easing.OutCubic }
        NumberAnimation { target: days; property: "opacity"; from: 0; to: 1; duration: Theme.durationResize; easing.type: Easing.OutCubic }
    }
    Connections {
        target: card.clock
        function onExpandedChanged() { if (card.clock.expanded) { card.today(); days.forceActiveFocus(); } }
    }

    PlasmaCalendar.EventPluginsManager {
        id: plugins
        enabledPlugins: card.conf.enabledCalendarPlugins
        onPluginsChanged: Qt.callLater(card.loadEvents)
    }
    PlasmaCalendar.Calendar {
        id: month
        days: 7
        weeks: 6
        firstDayOfWeek: card.conf.firstDayOfWeek > -1 ? card.conf.firstDayOfWeek : Qt.locale().firstDayOfWeek
        today: card.clock.now
        Component.onCompleted: { daysModel.setPluginsManager(plugins); card.today(); }
    }
    Connections {
        target: month.daysModel
        function onAgendaUpdated(date) { if (card.same(date, card.selected)) card.loadEvents(); }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: card.gu * 0.8
        spacing: card.gu * 0.4

        // ------------------------------------------------------------ month
        RowLayout {
            Layout.fillWidth: true
            spacing: card.gu * 0.3
            PlasmaComponents.Label {
                Layout.fillWidth: true
                Layout.leftMargin: card.gu * 0.4
                text: {
                    const name = Qt.locale().standaloneMonthName(month.displayedDate.getMonth());
                    return name.charAt(0).toUpperCase() + name.slice(1) + " " + month.displayedDate.getFullYear();
                }
                color: Theme.glassText
                font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.35
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            Chip {
                visible: !card.same(card.selected, card.clock.now) || month.displayedDate.getMonth() !== card.clock.now.getMonth()
                text: i18n("Today")
                implicitHeight: card.gu * 1.7
                onClicked: card.today()
            }
            IconButton { icon: "go-previous-symbolic"; label: i18n("Previous month"); onClicked: card.moveMonth(-1) }
            IconButton { icon: "go-next-symbolic"; label: i18n("Next month"); onClicked: card.moveMonth(1) }
        }

        Item {
            id: days
            Layout.fillWidth: true
            Layout.preferredHeight: card.gu * 16.2
            readonly property real side: card.conf.showWeekNumbers ? card.gu * 1.6 : 0
            readonly property real cell: (width - side) / 7
            readonly property real line: height / 7
            transform: Translate { id: shift }
            activeFocusOnTab: true
            Accessible.role: Accessible.Table
            Accessible.name: Qt.locale().toString(card.selected, Qt.locale().dateFormat(Locale.LongFormat))
            Keys.onLeftPressed: card.move(-1)
            Keys.onRightPressed: card.move(1)
            Keys.onUpPressed: card.move(-7)
            Keys.onDownPressed: card.move(7)
            Keys.onPressed: (event) => {
                event.accepted = true;
                if (event.key === Qt.Key_PageUp) card.moveMonth(-1);
                else if (event.key === Qt.Key_PageDown) card.moveMonth(1);
                else if (event.key === Qt.Key_Home) card.today();
                else event.accepted = false;
            }
            WheelHandler {
                property real sum: 0
                onWheel: (e) => {
                    sum += e.angleDelta.y;
                    if (Math.abs(sum) >= 120) { card.moveMonth(sum > 0 ? -1 : 1); sum = 0; }
                }
            }

            Repeater {
                model: 7
                PlasmaComponents.Label {
                    required property int index
                    x: days.side + index * days.cell
                    width: days.cell; height: days.line
                    text: Qt.locale().standaloneDayName((month.firstDayOfWeek + index) % 7, Locale.ShortFormat)
                    color: Theme.glassText
                    opacity: 0.55
                    font.pointSize: Kirigami.Theme.smallFont.pointSize * 1.05
                    font.weight: Font.Medium
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
            Repeater {
                model: card.conf.showWeekNumbers ? month.weeksModel : []
                PlasmaComponents.Label {
                    required property int index
                    required property int modelData
                    y: (index + 1) * days.line
                    width: days.side; height: days.line
                    text: modelData
                    color: Theme.glassText
                    opacity: 0.4
                    font.pointSize: Kirigami.Theme.smallFont.pointSize
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
            Repeater {
                model: month.daysModel
                Item {
                    id: day
                    required property int index
                    required property var model
                    readonly property date date: new Date(model.yearNumber, model.monthNumber - 1, model.dayNumber)
                    readonly property bool isToday: card.same(date, card.clock.now)
                    readonly property bool isSelected: card.same(date, card.selected)
                    x: days.side + (index % 7) * days.cell
                    y: (Math.floor(index / 7) + 1) * days.line
                    width: days.cell; height: days.line

                    Rectangle {
                        anchors.centerIn: parent
                        width: Math.min(parent.width, parent.height) - 2; height: width
                        radius: width / 2
                        color: day.isToday ? Theme.accent : Qt.rgba(1, 1, 1, day.isSelected ? 0.16 : area.containsMouse ? 0.09 : 0)
                        border.width: day.isSelected ? (days.activeFocus ? 2 : 1) : 0
                        border.color: day.isToday ? Theme.glassText : Qt.rgba(1, 1, 1, 0.45)
                        Behavior on color { ColorAnimation { duration: Theme.durationHover } }
                    }
                    PlasmaComponents.Label {
                        anchors.centerIn: parent
                        text: day.model.dayNumber
                        color: Theme.glassText
                        opacity: day.model.isCurrent || day.isToday ? 1 : 0.35
                        font.weight: day.isToday ? Font.Bold : Font.Medium
                    }
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: Math.round(parent.height * 0.13)
                        spacing: 2
                        opacity: day.model.isCurrent ? 1 : 0.4
                        Repeater {
                            model: Math.min(3, day.model.eventCount || 0)
                            Rectangle { width: 4; height: 4; radius: 2; color: day.isToday ? Theme.glassText : Theme.accentHover }
                        }
                    }
                    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: card.select(day.date) }
                }
            }
        }

        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Qt.rgba(1, 1, 1, 0.1) }

        // ----------------------------------------------------------- events
        RowLayout {
            Layout.fillWidth: true
            spacing: card.gu * 0.3
            PlasmaComponents.Label {
                Layout.fillWidth: true
                Layout.leftMargin: card.gu * 0.4
                text: card.same(card.selected, card.clock.now) ? i18n("Today")
                    : Qt.locale().toString(card.selected, Qt.locale().dateFormat(Locale.LongFormat))
                color: Theme.glassText
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            Loader { source: "AddEvent.qml" }
            IconButton { size: card.gu * 1.5; icon: "configure-symbolic"; label: i18n("Calendars and clock settings"); onClicked: card.clock.openSettings() }
        }
        ListView {
            id: agenda
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: count > 0
            clip: true
            spacing: Kirigami.Units.smallSpacing
            boundsBehavior: Flickable.StopAtBounds
            model: card.events
            delegate: Rectangle {
                id: event
                required property var modelData
                readonly property string hours: {
                    const e = modelData;
                    if (e.isAllDay) return i18n("All day");
                    const next = new Date(card.selected.getFullYear(), card.selected.getMonth(), card.selected.getDate() + 1);
                    const from = e.startDateTime > card.selected ? card.clock.timeText(e.startDateTime) : "";
                    const to = e.endDateTime < next ? card.clock.timeText(e.endDateTime) : "";
                    if (from === "" && to === "") return i18n("All day");
                    return from === to ? from : from === "" ? i18n("Until %1", to) : to === "" ? i18n("From %1", from) : from + " – " + to;
                }
                width: ListView.view.width
                height: Math.round(card.gu * 2.3)
                radius: Theme.radiusItem
                color: Qt.rgba(1, 1, 1, 0.06)
                Rectangle {
                    id: mark
                    anchors { left: parent.left; leftMargin: card.gu * 0.45; verticalCenter: parent.verticalCenter }
                    width: 4; height: parent.height * 0.6; radius: 2
                    color: event.modelData.eventColor || Theme.accent
                }
                Column {
                    anchors { left: mark.right; right: parent.right; margins: card.gu * 0.5; verticalCenter: parent.verticalCenter }
                    spacing: -2
                    PlasmaComponents.Label { width: parent.width; text: event.modelData.title; textFormat: Text.PlainText; elide: Text.ElideRight; color: Theme.glassText }
                    PlasmaComponents.Label { width: parent.width; text: event.hours; color: Theme.glassText; opacity: 0.6; elide: Text.ElideRight; font.pointSize: Kirigami.Theme.smallFont.pointSize }
                }
                HoverHandler { id: over }
                PlasmaComponents.ToolTip { text: event.modelData.description; visible: over.hovered && text !== ""; delay: 600 }
            }
        }
        PlasmaComponents.Label {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: agenda.count === 0
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: i18n("Nothing planned")
            color: Theme.glassText
            opacity: 0.6
        }
    }
}

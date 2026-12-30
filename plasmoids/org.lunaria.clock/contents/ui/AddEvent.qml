// Opens the calendar app, when one that Plasma knows is installed.
import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.digitalclock as DigitalClock

IconButton {
    visible: DigitalClock.ApplicationIntegration.calendarInstalled
    size: Kirigami.Units.gridUnit * 1.5
    icon: "list-add-symbolic"
    label: i18n("Add an event")
    onClicked: DigitalClock.ApplicationIntegration.launchCalendar()
}

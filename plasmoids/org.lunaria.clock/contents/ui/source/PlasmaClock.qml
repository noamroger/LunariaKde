// The time of a zone (the system's by default), from Plasma's own clock: it
// follows changes of the time and of the time zone, and wakes up on the minute.
import QtQuick
import org.kde.plasma.clock

Clock {
    onTimeZoneChanged: Date.timeZoneUpdated()
}

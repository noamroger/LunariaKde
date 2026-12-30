/*
 * Lunaria clock, shared by the lock screen and the login screen (SDDM).
 * lockscreen/Clock.qml and sddm/lunaria/Clock.qml must stay identical
 * (the CI checks it).
 *
 * Styles, as in the LunariaOS Customization app:
 *   classic   date above a large time
 *   inverted  large time above the date
 *   stacked   date above the hours, the minutes under them
 *   text      the time in words ("twelve o'clock")
 *   one       a short date above a large time
 *   bold      a huge, heavy time and nothing else (LunariaOS 2026 lock screen)
 */
import QtQuick

Item {
    id: clock

    property string style: "classic"
    property string fontFamily: "DM Sans"
    property real size: 96
    property color color: "#FFFFFF"
    property date now: new Date()

    implicitWidth: column.implicitWidth
    implicitHeight: column.implicitHeight

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: clock.now = new Date()
    }

    readonly property var smallWords: ["twelve", "one", "two", "three", "four", "five",
        "six", "seven", "eight", "nine", "ten", "eleven", "twelve", "thirteen",
        "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen"]
    readonly property var tens: ["", "", "twenty", "thirty", "forty", "fifty"]

    function minuteWords(m) {
        if (m === 0) {
            return "o'clock";
        }
        if (m < 10) {
            return "oh " + smallWords[m];
        }
        if (m < 20) {
            return smallWords[m];
        }
        return tens[Math.floor(m / 10)] + (m % 10 ? "-" + smallWords[m % 10] : "");
    }

    readonly property string hours: Qt.formatTime(now, "HH")
    readonly property string minutes: Qt.formatTime(now, "mm")
    readonly property string time: hours + ":" + minutes
    readonly property string longDate: now.toLocaleDateString(Qt.locale(), /^(en|C)/.test(Qt.locale().name) ? "dddd, MMMM d" : "dddd d MMMM")
    readonly property string shortDate: Qt.formatDate(now, "MM/dd")

    Column {
        id: column
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: Math.round(clock.size * 0.04)

        component Line: Text {
            anchors.horizontalCenter: parent.horizontalCenter
            color: clock.color
            font.family: clock.fontFamily
            horizontalAlignment: Text.AlignHCenter
            renderType: Text.QtRendering
        }

        // date above (classic, stacked, one)
        Line {
            visible: clock.style === "classic" || clock.style === "stacked" || clock.style === "one"
            text: clock.style === "one" ? clock.shortDate : clock.longDate
            font.pixelSize: Math.round(clock.size * 0.24)
            font.weight: Font.Medium
            opacity: 0.9
        }
        // one large line (classic, inverted, one)
        Line {
            visible: clock.style === "classic" || clock.style === "inverted" || clock.style === "one"
            text: clock.time
            font.pixelSize: clock.size
            font.weight: Font.DemiBold
        }
        // huge heavy time, slightly see-through
        Line {
            visible: clock.style === "bold"
            text: clock.hours + ":" + clock.minutes
            font.pixelSize: Math.round(clock.size * 1.9)
            font.weight: Font.Black
            font.letterSpacing: -clock.size * 0.04
            opacity: 0.86
        }
        // stacked hours and minutes, set tight
        Line {
            visible: clock.style === "stacked"
            text: clock.hours + "\n" + clock.minutes
            font.pixelSize: Math.round(clock.size * 1.1)
            font.weight: Font.Bold
            lineHeight: 0.82
        }
        // the time in words
        Line {
            visible: clock.style === "text"
            text: clock.smallWords[clock.now.getHours() % 12] + "\n"
                  + clock.minuteWords(clock.now.getMinutes())
            font.pixelSize: Math.round(clock.size * 0.62)
            font.weight: Font.DemiBold
        }
        // date below (inverted, text)
        Line {
            visible: clock.style === "inverted" || clock.style === "text"
            text: clock.longDate
            font.pixelSize: Math.round(clock.size * 0.24)
            font.weight: Font.Medium
            opacity: 0.9
        }
    }
}

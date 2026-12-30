// The time in the style chosen for the lock screen (set-clock-style.sh), so
// both show the same clock, and the date.
import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasma5support as P5Support
import "lunaria"
import "lunaria/words.js" as Words

Item {
    id: header
    property var clock
    property string style: "bold"
    readonly property real gu: Kirigami.Units.gridUnit
    readonly property bool dateFirst: style === "classic" || style === "one"
    readonly property string date: Qt.locale().toString(clock.now, style === "one"
        ? "ddd " + Qt.locale().dateFormat(Locale.ShortFormat).replace(/[\/. -]*y+[\/. -]*/i, "")
        : Qt.locale().dateFormat(Locale.LongFormat))

    // on two lines in the languages that need more room
    readonly property string words: {
        const w = Words.time(clock.now, Qt.locale().name);
        return w.join(w.join(" ").length > 22 ? "\n" : " ");
    }

    P5Support.DataSource {
        id: reader
        engine: "executable"
        readonly property string command: "cat \"${XDG_CONFIG_HOME:-$HOME/.config}/lunaria-clock-style\" 2>/dev/null"
        onNewData: (source, data) => {
            const s = (data["stdout"] || "").trim();
            header.style = ["bold", "classic", "inverted", "stacked", "text", "one"].indexOf(s) < 0 ? "bold" : s;
            disconnectSource(source);
        }
    }
    Connections {
        target: header.clock
        function onExpandedChanged() { if (header.clock.expanded) reader.connectSource(reader.command); }
    }
    Component.onCompleted: reader.connectSource(reader.command)

    Column {
        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; leftMargin: header.gu * 0.5 }
        spacing: 0

        DateLine { visible: header.dateFirst }
        PlasmaComponents.Label {
            readonly property string time: header.clock.timeText(header.clock.now)
            width: parent.width
            text: header.style === "text" ? header.words
                : header.style === "stacked" ? time.replace(/[:.h]/, "\n") : time
            color: Theme.glassText
            font.pixelSize: header.gu * (header.style === "bold" ? 3.6 : header.style === "stacked" ? 2.1
                                        : header.style === "text" ? 1.8 : 3.2)
            font.weight: header.style === "bold" ? Font.Black : header.style === "stacked" ? Font.Bold : Font.DemiBold
            font.letterSpacing: header.style === "bold" ? -header.gu * 0.06 : 0
            fontSizeMode: Text.HorizontalFit
            minimumPixelSize: header.gu
            lineHeight: header.style === "stacked" ? 0.8 : 0.95
        }
        DateLine { visible: !header.dateFirst }
    }
    component DateLine: PlasmaComponents.Label {
        width: parent.width
        text: header.date
        color: Theme.glassText
        opacity: 0.75
        elide: Text.ElideRight
        font.weight: Font.Medium
        font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.15
    }
}

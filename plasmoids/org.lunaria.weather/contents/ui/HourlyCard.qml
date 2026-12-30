// Hourly forecast: temperature curve with the value over each point, and the
// weather icon and hour under it. The curve draws itself when it appears.
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import "lunaria"
import "weather.js" as W

Card {
    id: card
    property var d
    property double now
    property bool expanded: false
    property color ink
    property color inkSoft
    signal toggle()

    readonly property int count: expanded
        ? Math.max(5, Math.min(24, Math.floor(chart.width / (Kirigami.Units.gridUnit * 2.4))))
        : Math.max(3, Math.min(6, Math.floor(chart.width / (Kirigami.Units.gridUnit * 2.6))))
    readonly property var hours: W.nextHours(d, now, count)
    readonly property real step: hours.length > 0 ? chart.width / hours.length : 0
    readonly property real low: hours.length ? Math.min.apply(null, hours.map((h) => h.temp)) : 0
    readonly property real high: hours.length ? Math.max.apply(null, hours.map((h) => h.temp)) : 1

    function px(i) { return step * (i + 0.5); }
    function py(t) {
        const top = chart.height * 0.24, bottom = chart.height * 0.56;
        if (high - low < 0.5) return (top + bottom) / 2;
        return bottom - (t - low) / (high - low) * (bottom - top);
    }

    property real progress: 1
    NumberAnimation { id: grow; target: card; property: "progress"; from: 0; to: 1; duration: Theme.durationScene; easing.type: Easing.OutCubic }
    onHoursChanged: { canvas.requestPaint(); }
    onDChanged: grow.restart()
    onExpandedChanged: grow.restart()
    onProgressChanged: canvas.requestPaint()
    onInkChanged: canvas.requestPaint()

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.largeSpacing
        spacing: 0

        RowLayout {
            Layout.fillWidth: true
            QQC2.Label {
                Layout.fillWidth: true
                text: i18n("Hourly")
                color: card.ink
                font.weight: Font.DemiBold
                font.pixelSize: Kirigami.Units.gridUnit * 0.82
            }
            ShowMore {
                expanded: card.expanded
                darkSky: card.darkSky
                bottomPadding: 0
                onClicked: card.toggle()
            }
        }

        Item {
            id: chart
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: -Kirigami.Units.largeSpacing + 1
            Layout.rightMargin: -Kirigami.Units.largeSpacing + 1
            onWidthChanged: canvas.requestPaint()
            onHeightChanged: canvas.requestPaint()

            Canvas {
                id: canvas
                anchors.fill: parent
                onPaint: {
                    const c = getContext("2d");
                    c.reset();
                    const n = card.hours.length;
                    if (n < 2) return;
                    const end = card.px(0) + (card.px(n - 1) - card.px(0)) * card.progress;
                    c.save();
                    c.beginPath();
                    c.rect(0, 0, end + 1, height);
                    c.clip();
                    // area under the curve
                    const g = c.createLinearGradient(0, card.py(card.high), 0, height * 0.7);
                    g.addColorStop(0, Qt.rgba(1, 1, 1, card.darkSky ? 0.16 : 0.45));
                    g.addColorStop(1, Qt.rgba(1, 1, 1, 0));
                    c.fillStyle = g;
                    c.beginPath();
                    c.moveTo(card.px(0), height * 0.7);
                    for (let i = 0; i < n; i++) c.lineTo(card.px(i), card.py(card.hours[i].temp));
                    c.lineTo(card.px(n - 1), height * 0.7);
                    c.closePath();
                    c.fill();
                    // curve
                    c.strokeStyle = card.darkSky ? "#9CC3FF" : "#2F7BF5";
                    c.lineWidth = 2;
                    c.lineJoin = "round";
                    c.beginPath();
                    for (let i = 0; i < n; i++) {
                        const x = card.px(i), y = card.py(card.hours[i].temp);
                        if (i === 0) c.moveTo(x, y); else c.lineTo(x, y);
                    }
                    c.stroke();
                    // points
                    for (let i = 0; i < n; i++) {
                        c.beginPath();
                        c.arc(card.px(i), card.py(card.hours[i].temp), 3.5, 0, Math.PI * 2);
                        c.fillStyle = card.darkSky ? "#2F3749" : "white";
                        c.fill();
                        c.stroke();
                    }
                    c.restore();
                }
            }

            Repeater {
                model: card.hours
                Item {
                    required property var modelData
                    required property int index
                    x: card.px(index) - width / 2
                    width: card.step
                    height: chart.height
                    opacity: card.progress >= index / Math.max(1, card.hours.length - 1) ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: Theme.durationHover; easing.type: Easing.OutCubic } }

                    QQC2.Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: card.py(parent.modelData.temp) - height - 6
                        text: W.deg(parent.modelData.temp)
                        color: card.ink
                        font.weight: Font.DemiBold
                        font.pixelSize: Kirigami.Units.gridUnit * 0.72
                    }
                    WeatherIcon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: parent.height * 0.86 - height
                        width: Kirigami.Units.iconSizes.smallMedium; height: width
                        code: parent.modelData.code
                        isDay: parent.modelData.isDay
                    }
                    QQC2.Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        text: parent.index === 0 ? i18n("Now") : W.hour(parent.modelData.time, card.d.offset)
                        color: parent.index === 0 ? card.ink : card.inkSoft
                        font.weight: parent.index === 0 ? Font.Bold : Font.Normal
                        font.pixelSize: Kirigami.Units.gridUnit * 0.68
                    }
                }
            }
        }
    }
}

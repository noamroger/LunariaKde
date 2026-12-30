// Daily forecast: date, weekday, icon, low and high
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import "weather.js" as W

Card {
    id: card
    property var d                    // parsed weather of the city
    property bool expanded: false
    property color ink
    property color inkSoft
    signal toggle()

    readonly property real rowHeight: expanded
        ? Math.max(Kirigami.Units.gridUnit * 2.1, Math.min(Kirigami.Units.gridUnit * 3, (height - Kirigami.Units.gridUnit * 3) / Math.ceil((d ? d.daily.length : 10) / 2)))
        : Kirigami.Units.gridUnit * 2.1
    readonly property int fits: Math.max(1, Math.floor((height - Kirigami.Units.gridUnit * 2.6) / rowHeight))
    readonly property var days: d ? d.daily.slice(0, expanded ? d.daily.length : fits) : []

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.smallSpacing * 2
        spacing: 0

        GridLayout {
            Layout.fillWidth: true
            columns: card.expanded && card.width > Kirigami.Units.gridUnit * 30 ? 2 : 1
            columnSpacing: Kirigami.Units.largeSpacing
            rowSpacing: 0
            Repeater {
                model: card.days
                MouseArea {
                    id: day
                    required property var modelData
                    required property int index
                    Layout.fillWidth: true
                    Layout.preferredHeight: card.rowHeight
                    hoverEnabled: true
                    Rectangle {
                        anchors.fill: parent
                        radius: 10
                        color: card.ink
                        opacity: day.index === 0 ? 0.07 : day.containsMouse ? 0.05 : 0
                    }
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Kirigami.Units.largeSpacing
                        anchors.rightMargin: Kirigami.Units.largeSpacing
                        spacing: Kirigami.Units.largeSpacing
                        WeatherIcon {
                            Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                            Layout.preferredHeight: Layout.preferredWidth
                            code: day.modelData.code
                            isDay: true
                        }
                        QQC2.Label {
                            text: W.dayMonth(day.modelData.time, card.d.offset)
                            color: card.ink
                            font.weight: Font.DemiBold
                            font.pixelSize: Kirigami.Units.gridUnit * 0.82
                        }
                        QQC2.Label {
                            Layout.fillWidth: true
                            text: day.index === 0 ? i18n("Today") : Qt.locale().dayName(W.weekday(day.modelData.time, card.d.offset), Locale.ShortFormat)
                            color: card.inkSoft
                            elide: Text.ElideRight
                            font.pixelSize: Kirigami.Units.gridUnit * 0.82
                        }
                        QQC2.Label {
                            Layout.preferredWidth: Kirigami.Units.gridUnit * 1.6
                            horizontalAlignment: Text.AlignRight
                            text: Math.round(day.modelData.min)
                            color: card.inkSoft
                            font.pixelSize: Kirigami.Units.gridUnit * 0.82
                        }
                        QQC2.Label {
                            Layout.preferredWidth: Kirigami.Units.gridUnit * 1.4
                            horizontalAlignment: Text.AlignRight
                            text: Math.round(day.modelData.max)
                            color: card.ink
                            font.weight: Font.DemiBold
                            font.pixelSize: Kirigami.Units.gridUnit * 0.82
                        }
                    }
                }
            }
        }
        Item { Layout.fillHeight: true }
        ShowMore {
            Layout.alignment: Qt.AlignRight
            expanded: card.expanded
            darkSky: card.darkSky
            onClicked: card.toggle()
        }
    }
}

// Sunrise or sunset: next time and a countdown
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import "weather.js" as W

Card {
    id: card
    property var d
    property bool rise: true
    property double now
    property color ink
    property color inkSoft
    readonly property double at: d ? W.next(rise ? d.sunrise : d.sunset, now) : 0

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.largeSpacing
        spacing: 0
        RowLayout {
            Layout.fillWidth: true
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                QQC2.Label {
                    text: card.rise ? i18n("Sunrise") : i18n("Sunset")
                    color: card.ink
                    font.weight: Font.DemiBold
                    font.pixelSize: Kirigami.Units.gridUnit * 0.82
                }
                QQC2.Label {
                    Layout.fillWidth: true
                    visible: card.at > 0
                    text: i18n("In %1", W.countdown(card.at - card.now))
                    color: card.inkSoft
                    elide: Text.ElideRight
                    font.pixelSize: Kirigami.Units.gridUnit * 0.68
                }
            }
            SunGlyph {
                Layout.alignment: Qt.AlignTop
                Layout.preferredWidth: Kirigami.Units.gridUnit * 1.3
                Layout.preferredHeight: Layout.preferredWidth
                rise: card.rise
                color: card.ink
            }
        }
        Item { Layout.fillHeight: true }
        QQC2.Label {
            text: card.at > 0 ? W.clock(card.at, card.d.offset) : "–"
            color: card.ink
            font.weight: Font.DemiBold
            font.pixelSize: Kirigami.Units.gridUnit * 1.15
        }
    }
}

// Standby: the sky full size with a big clock, the date and the weather of the
// selected city. Click anywhere or press Escape to go back.
import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import "lunaria"
import "weather.js" as W

Item {
    id: standby
    property var w
    property var pal
    property string kind
    property bool night
    property bool shown: false
    signal close()

    readonly property var d: w.now_
    readonly property real gu: Kirigami.Units.gridUnit
    visible: opacity > 0
    opacity: shown ? 1 : 0
    scale: shown ? 1 : 1.04
    Behavior on opacity { NumberAnimation { duration: Theme.durationLeave; easing.type: Easing.OutCubic } }
    Behavior on scale { NumberAnimation { duration: Theme.durationReveal; easing.type: Easing.OutCubic } }
    onShownChanged: if (shown) forceActiveFocus()
    Keys.onEscapePressed: close()

    Item {
        anchors.fill: parent
        layer.enabled: true
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: mask
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1
        }
        Sky {
            anchors.fill: parent
            kind: standby.kind
            night: standby.night
            topColor: standby.pal.heroTop
            bottomColor: standby.pal.baseTop
            animate: standby.shown
        }
    }
    Rectangle {
        id: mask
        anchors.fill: parent
        radius: 22
        visible: false
        layer.enabled: true
    }

    MouseArea {
        anchors.fill: parent
        onClicked: standby.close()
    }

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 0
        QQC2.Label {
            Layout.alignment: Qt.AlignHCenter
            text: standby.d ? W.clock(standby.w.now, standby.d.offset)
                            : Qt.formatTime(new Date(standby.w.now), "H:mm")
            color: "white"
            font.pixelSize: Math.min(standby.height * 0.34, standby.width * 0.2)
            font.weight: Font.DemiBold
            lineHeight: 0.85
        }
        QQC2.Label {
            Layout.alignment: Qt.AlignHCenter
            text: Qt.locale().toString(new Date(standby.w.now + (standby.d ? standby.d.offset * 1000 + new Date().getTimezoneOffset() * 60000 : 0)), "dddd d MMMM")
            color: Qt.rgba(1, 1, 1, 0.8)
            font.pixelSize: standby.gu * 1.3
        }
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: standby.gu * 1.5
            visible: !!standby.d
            spacing: standby.gu * 0.6
            WeatherIcon {
                Layout.preferredWidth: standby.gu * 2.2
                Layout.preferredHeight: Layout.preferredWidth
                code: standby.d ? standby.d.code : 0
                isDay: standby.d ? standby.d.isDay : true
            }
            QQC2.Label {
                text: standby.d ? W.deg(standby.d.temp) : ""
                color: "white"
                font.pixelSize: standby.gu * 2
                font.weight: Font.DemiBold
            }
            QQC2.Label {
                text: standby.w.city && standby.d ? standby.w.city.name + " · " + i18n(W.label(standby.d.code, standby.d.isDay)) : ""
                color: Qt.rgba(1, 1, 1, 0.8)
                font.pixelSize: standby.gu * 1.3
            }
        }
    }
}

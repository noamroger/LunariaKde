// The volume, brightness, keyboard layout, Wi-Fi... pill above the bar.
//
// Plasma loads this file in place of its own and sets the properties below, so
// every key and event that had an indicator keeps it. Plasma 6.4 and newer take
// it from the QML module org.kde.plasma.workspace.osd (install.d/50-notifications.sh
// puts ours first), older ones from contents/osd of the shell package.
import QtQuick
import QtQuick.Effects
import QtQuick.Window
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents
import "lunaria"

PlasmaCore.Dialog {
    id: osd

    // ------------------------------------------------------- set by Plasma
    property int timeout: 1800
    property var osdValue
    property int osdMaxValue: 100
    property string osdAdditionalText: ""
    property string icon
    property bool showingProgress: false

    type: PlasmaCore.Dialog.OnScreenDisplay
    location: PlasmaCore.Types.Floating
    outputOnly: true
    backgroundHints: PlasmaCore.Dialog.NoBackground

    // KWin centres this window at two thirds of the free part of the screen and
    // lets nobody move it. So the window is a tall transparent one, that clicks
    // go through, and the pill sits at the right height inside.
    readonly property int bar: Kirigami.Units.gridUnit * 3.4      // height taken by the bar
    readonly property int free: Screen.height - bar
    readonly property int gap: Kirigami.Units.gridUnit

    mainItem: Item {
        id: stage
        width: Math.max(pill.width, Kirigami.Units.gridUnit * 24) + Kirigami.Units.gridUnit * 4
        height: Math.round(osd.free * 2 / 3)

        Rectangle {
            id: pill
            readonly property int percent: osd.showingProgress ? Math.round(Number(osd.osdValue) || 0) : 0
            readonly property bool loud: percent > 100
            readonly property string text: String((osd.showingProgress ? osd.osdAdditionalText : osd.osdValue) ?? "")

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: osd.gap
            width: Math.round(row.implicitWidth + Kirigami.Units.gridUnit * 1.8)
            height: Math.round(Math.max(Kirigami.Units.gridUnit * 2.6, row.implicitHeight + Kirigami.Units.gridUnit * 1.2))
            radius: Math.min(height / 2, Kirigami.Units.gridUnit * 1.5)
            color: Qt.rgba(Theme.glass.r, Theme.glass.g, Theme.glass.b, 0.92)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.16)
            Behavior on width { enabled: osd.visible; NumberAnimation { duration: Theme.durationResize; easing.type: Easing.OutCubic } }

            property real reveal: 1
            opacity: reveal
            scale: 0.92 + 0.08 * reveal
            transformOrigin: Item.Bottom
            transform: Translate { y: (1 - pill.reveal) * Kirigami.Units.gridUnit }
            NumberAnimation {
                id: intro
                target: pill; property: "reveal"
                from: 0; to: 1; duration: Theme.durationResize; easing.type: Easing.OutCubic
            }
            layer.enabled: true
            layer.effect: MultiEffect {
                autoPaddingEnabled: true
                shadowEnabled: true
                shadowColor: "#000000"
                shadowOpacity: 0.35
                shadowBlur: 0.8
                blurMax: 28
                shadowVerticalOffset: 5
            }

            Accessible.role: Accessible.Indicator
            Accessible.name: osd.showingProgress ? percentLabel.text : text

            Row {
                id: row
                anchors.centerIn: parent
                spacing: Kirigami.Units.largeSpacing * 1.5

                Kirigami.Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: osd.icon !== ""
                    width: Kirigami.Units.iconSizes.smallMedium; height: width
                    // Plasma's indicators are drawn in white; the icon of a music
                    // player keeps its colours
                    readonly property bool symbol: /^(audio-|microphone-|input-|video-display|keyboard-|network-|preferences-system-bluetooth|notifications|system-suspend|battery-|speedometer|redshift|camera|tablet)/.test(osd.icon)
                    source: symbol && !osd.icon.endsWith("-symbolic") ? osd.icon + "-symbolic" : osd.icon
                    fallback: osd.icon
                    color: symbol ? Theme.glassText : "transparent"
                    isMask: symbol
                    animated: false
                }
                PlasmaComponents.Label {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: text !== ""
                    width: Math.min(implicitWidth, Kirigami.Units.gridUnit * (osd.showingProgress ? 8 : 20))
                    text: pill.text
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: Theme.glassText
                    font.weight: Font.Medium
                }
                Rectangle {   // the level; above 100 % the part too loud is orange
                    id: track
                    anchors.verticalCenter: parent.verticalCenter
                    visible: osd.showingProgress
                    width: Kirigami.Units.gridUnit * 11
                    height: Math.round(Kirigami.Units.gridUnit * 0.45)
                    radius: height / 2
                    color: Qt.rgba(1, 1, 1, 0.18)
                    readonly property real max: Math.max(1, osd.osdMaxValue)
                    Rectangle {
                        height: parent.height
                        radius: parent.radius
                        color: Theme.neutral
                        visible: pill.loud
                        width: track.width * Math.min(1, pill.percent / track.max)
                    }
                    Rectangle {
                        height: parent.height
                        radius: parent.radius
                        color: Theme.accent
                        visible: pill.percent > 0
                        width: Math.max(height, track.width * Math.min(100, pill.percent) / track.max)
                        Behavior on width { enabled: osd.visible; NumberAnimation { duration: Theme.durationPress; easing.type: Easing.OutCubic } }
                    }
                }
                PlasmaComponents.Label {
                    id: percentLabel
                    anchors.verticalCenter: parent.verticalCenter
                    visible: osd.showingProgress
                    width: widest.width
                    horizontalAlignment: Text.AlignRight
                    text: i18nd("lunaria", "%1%", pill.percent)
                    color: pill.loud ? Theme.neutral : Theme.glassText
                    font.weight: Font.DemiBold
                    TextMetrics { id: widest; font: percentLabel.font; text: "100% " }
                }
            }
        }
    }
    onVisibleChanged: if (visible) intro.restart()
}

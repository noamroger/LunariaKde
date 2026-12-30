// Quick status card: network and battery, with shortcuts to their settings.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCMUtils
import "lunaria"

GlassCard {
    id: card
    property string networkIcon
    property string networkLabel
    property bool hasBattery
    property string batteryIcon
    property int batteryPercent
    property bool charging
    tint: Theme.glass
    tintStrength: 0.35

    component Row2: RowLayout {
        property alias icon: ic.source
        property alias title: t.text
        property alias detail: d.text
        property string kcm
        spacing: Kirigami.Units.largeSpacing
        Rectangle {
            Layout.preferredWidth: Kirigami.Units.gridUnit * 2.2
            Layout.preferredHeight: Layout.preferredWidth
            radius: width / 2
            color: Theme.accent
            Kirigami.Icon { id: ic; anchors.centerIn: parent; width: Kirigami.Units.iconSizes.smallMedium; height: width; color: "white"; isMask: true }
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            PlasmaComponents.Label { id: t; color: "white"; font.weight: Font.DemiBold }
            PlasmaComponents.Label { id: d; color: Qt.rgba(1, 1, 1, 0.7); elide: Text.ElideRight; Layout.fillWidth: true }
        }
        PlasmaComponents.ToolButton {
            icon.name: "configure"
            onClicked: KCMUtils.KCMLauncher.openSystemSettings(parent.kcm)
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.smallSpacing
        spacing: Kirigami.Units.smallSpacing * 2

        Item { Layout.fillHeight: true }
        Row2 {
            Layout.fillWidth: true
            icon: card.networkIcon
            title: i18n("Network")
            detail: card.networkLabel !== "" ? card.networkLabel.split("\n")[0] : i18n("Not connected")
            kcm: "kcm_networkmanagement"
        }
        Row2 {
            Layout.fillWidth: true
            visible: card.hasBattery
            icon: card.batteryIcon
            title: i18n("Battery · %1%", card.batteryPercent)
            detail: card.charging ? i18n("Charging") : i18n("On battery")
            kcm: "kcm_powerdevilprofilesconfig"
        }
        Row2 {
            Layout.fillWidth: true
            icon: "network-bluetooth-symbolic"
            title: i18n("Bluetooth")
            detail: i18n("Devices and pairing")
            kcm: "kcm_bluetooth"
        }
        Row2 {
            Layout.fillWidth: true
            icon: "audio-volume-high-symbolic"
            title: i18n("Sound")
            detail: i18n("Volume and devices")
            kcm: "kcm_pulseaudio"
        }
        Item { Layout.fillHeight: true }
    }
}

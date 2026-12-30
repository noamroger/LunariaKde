// Battery, power profile and "keep awake".
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "lunaria"

Page {
    id: page
    property var power               // null without powerdevil
    required property var battery    // main.qml
    title: i18n("Power")
    kcm: "kcm_powerdevilprofilesconfig"

    ListRow {
        Layout.fillWidth: true
        visible: page.battery.hasBattery
        clickable: false
        icon: page.battery.batteryIcon()
        title: i18n("Battery · %1%", page.battery.batteryPercent)
        detail: page.battery.batteryState
    }
    Repeater {
        model: page.power ? page.power.profiles : []
        delegate: ListRow {
            id: row
            required property string modelData
            Layout.fillWidth: true
            icon: page.power.icon(modelData)
            title: page.power.title(modelData)
            detail: modelData === "power-saver" ? i18n("Quieter, and the battery lasts longer")
                : modelData === "performance" ? i18n("Faster, and uses more power") : i18n("For everyday use")
            selected: page.power.profile === modelData
            clickable: !selected
            onClicked: page.power.setProfile(modelData)
            Kirigami.Icon {
                visible: row.selected
                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                Layout.preferredHeight: Layout.preferredWidth
                source: "checkmark-symbolic"
                color: Theme.accentHover
                isMask: true
            }
        }
    }
    ListRow {
        Layout.fillWidth: true
        visible: !!page.power
        clickable: false
        icon: "system-suspend-inhibited-symbolic"
        title: i18n("Keep awake")
        detail: i18n("No sleep and no screen lock")
        GlassSwitch {
            label: i18n("Keep awake")
            checked: !!page.power && page.power.awake
            onToggled: page.power.setAwake(!page.power.awake)
        }
    }
    Item { Layout.fillHeight: true }
}

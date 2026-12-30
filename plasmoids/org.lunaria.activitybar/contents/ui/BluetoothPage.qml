// Paired Bluetooth devices: connect and disconnect.
import QtQuick
import QtQuick.Layouts
import org.kde.bluezqt as BluezQt
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import "lunaria"

Page {
    id: page
    required property var bluetooth
    title: i18n("Bluetooth")
    kcm: "kcm_bluetooth"
    switchable: true
    on: bluetooth.on
    onToggled: bluetooth.setOn(!bluetooth.on)

    readonly property var paired: BluezQt.Manager.devices.filter(d => d.paired)
        .sort((a, b) => b.connected - a.connected || a.name.localeCompare(b.name))

    function iconFor(device) {
        switch (device.type) {
        case BluezQt.Device.Headset: case BluezQt.Device.Headphones: return "audio-headphones-symbolic";
        case BluezQt.Device.OtherAudio: return "audio-speakers-symbolic";
        case BluezQt.Device.Mouse: return "input-mouse-symbolic";
        case BluezQt.Device.Keyboard: return "input-keyboard-symbolic";
        case BluezQt.Device.Joypad: return "input-gaming-symbolic";
        case BluezQt.Device.Phone: return "smartphone-symbolic";
        case BluezQt.Device.Computer: return "computer-symbolic";
        default: return "network-bluetooth-symbolic";
        }
    }

    CardList {
        visible: page.on && count > 0
        model: page.paired
        delegate: ListRow {
            id: row
            required property var modelData
            property var call: null
            readonly property bool busy: !!call
            property bool failed: false
            width: ListView.view.width
            icon: page.iconFor(modelData)
            title: modelData.name
            detail: busy ? i18n("Please wait…") : failed ? i18n("Could not connect")
                : modelData.connected ? (modelData.battery ? i18n("Connected · %1%", modelData.battery.percentage) : i18n("Connected"))
                : i18n("Not connected")
            selected: modelData.connected
            clickable: !busy && !modelData.connected
            function start(call) {
                failed = false;
                row.call = call;
                call.finished.connect(c => {
                    row.failed = c.error !== 0;
                    row.call = null;
                });
            }
            onClicked: start(modelData.connectToDevice())
            PlasmaComponents.BusyIndicator {
                visible: row.busy
                Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                Layout.preferredHeight: Layout.preferredWidth
            }
            TextButton {
                visible: row.modelData.connected && !row.busy
                text: i18n("Disconnect")
                onClicked: row.start(row.modelData.disconnectFromDevice())
            }
        }
    }
    EmptyNote {
        visible: !page.on || page.paired.length === 0
        icon: page.on ? "network-bluetooth-symbolic" : "network-bluetooth-inactive-symbolic"
        text: page.on ? i18n("No paired device yet") : i18n("Bluetooth is off")
    }
    TextButton {
        Layout.alignment: Qt.AlignHCenter
        visible: page.on
        icon: "list-add-symbolic"
        text: i18n("Pair a device")
        onClicked: { page.pairRequested(); page.closeRequested(); }
    }
    signal pairRequested()
}

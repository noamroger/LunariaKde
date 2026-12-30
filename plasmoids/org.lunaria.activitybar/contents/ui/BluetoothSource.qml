// Bluetooth state (BluezQt). Loaded through a Loader: without BluezQt or
// without an adapter, the icon is hidden.
import QtQuick
import org.kde.bluezqt as BluezQt

QtObject {
    readonly property bool available: BluezQt.Manager.adapters.length > 0
    readonly property bool on: BluezQt.Manager.bluetoothOperational
    readonly property var connectedDevices: BluezQt.Manager.connectedDevices
    readonly property bool connected: connectedDevices.length > 0
    readonly property string deviceNames: connectedDevices.map(d => d.name).join(", ")
    readonly property string iconName: !on ? "network-bluetooth-inactive-symbolic"
        : connected ? "network-bluetooth-activated-symbolic" : "network-bluetooth-symbolic"

    function setOn(enable) {
        BluezQt.Manager.bluetoothBlocked = !enable;
        for (const adapter of BluezQt.Manager.adapters) {
            adapter.powered = enable;
        }
    }
}

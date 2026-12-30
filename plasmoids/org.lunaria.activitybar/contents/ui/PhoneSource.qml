// Phones and tablets connected with KDE Connect. Loaded through a Loader:
// without KDE Connect, the pill and the card are hidden.
import QtQuick
import org.kde.kdeconnect as KDEConnect

Item {
    id: source
    readonly property alias devices: list
    readonly property int count: list.count
    property var first: null

    KDEConnect.DevicesModel {
        id: connected
        displayFilter: KDEConnect.DevicesModel.Paired | KDEConnect.DevicesModel.Reachable
    }
    Instantiator {
        id: list
        model: connected
        onObjectAdded: Qt.callLater(() => source.first = list.objectAt(0))
        onObjectRemoved: Qt.callLater(() => source.first = list.count > 0 ? list.objectAt(0) : null)
        delegate: QtObject {
            id: phone
            required property var model
            readonly property string deviceId: model.deviceId
            readonly property string name: model.name
            readonly property var device: KDEConnect.DeviceDbusInterfaceFactory.create(deviceId)
            readonly property int charge: battery ? battery.charge : -1
            readonly property bool charging: !!battery && battery.isCharging
            readonly property var battery: batteryPlugin.available
                ? KDEConnect.DeviceBatteryDbusInterfaceFactory.create(deviceId) : null

            readonly property var batteryPlugin: KDEConnect.PluginChecker { pluginName: "battery"; device: phone.device }
            readonly property var ringPlugin: KDEConnect.PluginChecker { pluginName: "findmyphone"; device: phone.device }
            readonly property var filesPlugin: KDEConnect.PluginChecker { pluginName: "sftp"; device: phone.device }
            readonly property var clipboardPlugin: KDEConnect.PluginChecker { pluginName: "clipboard"; device: phone.device }
            readonly property bool canRing: ringPlugin.available
            readonly property bool canBrowse: filesPlugin.available
            readonly property bool canSendClipboard: clipboardPlugin.available

            function ring() { KDEConnect.FindMyPhoneDbusInterfaceFactory.create(deviceId).ring(); }
            function browse() { KDEConnect.SftpDbusInterfaceFactory.create(deviceId).startBrowsing(); }
            function sendClipboard() { KDEConnect.ClipboardDbusInterfaceFactory.create(deviceId).sendClipboard(); }
        }
    }
}

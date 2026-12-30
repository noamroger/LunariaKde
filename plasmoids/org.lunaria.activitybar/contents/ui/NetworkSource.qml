// Network state from Plasma's network applet library (plasma-nm).
// Loaded through a Loader: when plasma-nm is missing, main.qml falls back.
import QtQuick
import org.kde.plasma.networkmanagement as PlasmaNM

Item {
    id: source
    readonly property string iconName: icon.connectionIcon || "network-wireless-available"   // empty while KDE has no access point yet
    readonly property string label: status.activeConnections
    readonly property bool connected: status.activeConnections !== "" && !icon.connecting
        && status.connectivity !== 1   // NetworkManager: no connection at all
        && !/unavailable|disconnected|-available/.test(iconName)

    readonly property bool wifiAvailable: devices.wirelessDeviceAvailable
    readonly property bool airplane: PlasmaNM.Configuration.airplaneModeEnabled
    readonly property bool wifiBlocked: airplane || !radios.wirelessHwEnabled
    readonly property bool wifiOn: wifiAvailable && !wifiBlocked && radios.wirelessEnabled
    readonly property string wifiName: wireless.wifiSSID
    readonly property alias handler: handler

    function setWifi(on) {
        if (on && airplane) setAirplane(false);
        handler.enableWireless(on);
    }
    function setAirplane(on) {
        handler.enableAirplaneMode(on);
        PlasmaNM.Configuration.airplaneModeEnabled = on;
    }

    PlasmaNM.NetworkStatus { id: status }
    PlasmaNM.ConnectionIcon { id: icon; connectivity: status.connectivity }
    PlasmaNM.AvailableDevices { id: devices }
    PlasmaNM.EnabledConnections { id: radios }
    PlasmaNM.WirelessStatus { id: wireless }
    PlasmaNM.Handler { id: handler }
}

// Network state from Plasma's network applet library (plasma-nm).
// Loaded through a Loader: when plasma-nm is missing, main.qml falls back.
import QtQuick
import org.kde.plasma.networkmanagement as PlasmaNM

Item {
    readonly property string iconName: icon.connectionIcon
    readonly property string label: status.activeConnections

    PlasmaNM.NetworkStatus { id: status }
    PlasmaNM.ConnectionIcon { id: icon; connectivity: status.connectivity }
}

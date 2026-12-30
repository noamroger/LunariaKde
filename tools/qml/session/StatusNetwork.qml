// Kind and strength of the connection, from Plasma's network applet. Load it
// with a Loader: without plasma-nm it only fails to appear.
import QtQuick
import org.kde.plasma.networkmanagement as PlasmaNM

Item {
    readonly property string icon: connection.connectionIcon
    readonly property bool wireless: icon.indexOf("network-wireless") === 0
    readonly property bool wired: icon.indexOf("network-wired") === 0
    readonly property bool present: (wireless || wired) && !/disconnected|unavailable|available|off/.test(icon)
    // names end with -0, -20, ... -100 or, for hotspots, have no level
    readonly property int strength: {
        const m = icon.match(/wireless.*?-(\d+)/);
        return m ? parseInt(m[1]) : 100;
    }
    PlasmaNM.NetworkStatus { id: status }
    PlasmaNM.ConnectionIcon { id: connection; connectivity: status.connectivity }
}

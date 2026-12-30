// Battery level, from Plasma. Load it with a Loader: on an unknown version of
// Plasma it only fails to appear.
import QtQuick
import org.kde.plasma.private.battery

Item {
    readonly property bool present: control.hasInternalBatteries
    readonly property int percent: control.percent
    readonly property bool charging: control.pluggedIn
    BatteryControlModel { id: control }
}

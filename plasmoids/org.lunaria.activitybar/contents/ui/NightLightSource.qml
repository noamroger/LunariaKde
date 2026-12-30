// Night light of KWin, over D-Bus (Plasma 6.2+). Loaded through a Loader.
// The switch is the setting itself: with a schedule, "on" follows it.
import QtQuick
import org.kde.plasma.workspace.dbus as DBus

DBus.Properties {
    busType: DBus.BusType.Session
    service: "org.kde.KWin.NightLight"
    path: "/org/kde/KWin/NightLight"
    iface: "org.kde.KWin.NightLight"

    readonly property bool available: Boolean(properties.available)
    readonly property bool on: Boolean(properties.enabled)
    readonly property bool warm: Boolean(properties.running) && Number(properties.currentTemperature) < 6400
    readonly property double next: Number(properties.scheduledTransitionDateTime) * 1000
    readonly property string time: next > 0
        ? new Date(next).toLocaleTimeString(Qt.locale(), Locale.ShortFormat).replace(/(\d+:\d\d):\d\d/, "$1") : ""
    readonly property string detail: !on ? i18n("Off")
        : time === "" || Number(properties.mode) === 3 ? i18n("On")
        : warm ? i18n("Until %1", time) : i18n("From %1", time)
    readonly property string command: "kwriteconfig6 --file kwinrc --group NightColor --key Active --type bool --notify "
}

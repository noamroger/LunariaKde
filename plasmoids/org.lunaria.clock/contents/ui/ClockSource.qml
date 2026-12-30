// The current time of a time zone, or of the system when "zone" is empty.
import QtQuick

Item {
    id: clock
    property string zone: ""
    property bool seconds: false
    readonly property var dateTime: impl.item ? impl.item.dateTime : new Date()
    readonly property string timeZone: impl.item ? "" + (impl.item.systemZone || impl.item.timeZone) : ""
    visible: false

    function configure() {
        if (!impl.item) return;
        if (zone !== "") impl.item.timeZone = zone;
        impl.item.trackSeconds = seconds;
    }
    onZoneChanged: configure()
    onSecondsChanged: configure()

    Loader {
        id: impl
        source: "source/PlasmaClock.qml"
        onStatusChanged: if (status === Loader.Error && source.toString().endsWith("PlasmaClock.qml")) {
            impl.source = "source/EngineClock.qml";
        }
        onLoaded: clock.configure()
    }
}

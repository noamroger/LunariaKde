// Same properties as PlasmaClock.qml, for the versions of Plasma without
// org.kde.plasma.clock.
import QtQuick
import org.kde.plasma.plasma5support as P5Support

QtObject {
    id: clock
    property string timeZone: ""
    readonly property string systemZone: local["Timezone"] || ""
    property bool trackSeconds: false
    readonly property var local: engine.data["Local"] || ({})
    readonly property var dateTime: {
        const zone = timeZone !== "" ? engine.data[timeZone] : null;
        const now = local["DateTime"] || new Date();
        if (!zone) return now;
        return new Date(now.getTime() + (zone["Offset"] - local["Offset"]) * 1000);
    }
    readonly property P5Support.DataSource engine: P5Support.DataSource {
        engine: "time"
        connectedSources: clock.timeZone !== "" ? ["Local", clock.timeZone] : ["Local"]
        interval: clock.trackSeconds ? 1000 : 60000
        intervalAlignment: clock.trackSeconds ? P5Support.Types.NoAlignment : P5Support.Types.AlignToMinute
    }
}

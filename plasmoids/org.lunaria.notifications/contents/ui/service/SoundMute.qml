// Silences notification sounds during "Do not disturb" (plasma-pa). Loaded
// through a Loader: without plasma-pa, sounds are left alone.
import QtQml
import org.kde.plasma.private.volume

Instantiator {
    id: streams
    property var stream: null
    model: StreamRestoreModel {}
    delegate: QtObject {
        required property var model
        readonly property string name: model.Name
        readonly property bool muted: model.Muted
        function setMuted(on) { model.Muted = on; }
    }
    onObjectAdded: (index, object) => {
        if (object.name === "sink-input-by-media-role:event") {
            streams.stream = object;
        }
    }
    onObjectRemoved: (index, object) => {
        if (object === streams.stream) {
            streams.stream = null;
        }
    }
}

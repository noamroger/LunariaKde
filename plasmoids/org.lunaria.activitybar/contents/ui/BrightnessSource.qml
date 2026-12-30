// Screen brightness from Plasma's brightness applet library (Plasma 6.2+).
// Loaded through a Loader: without it, or when no screen can be dimmed, the
// slider is hidden.
import QtQuick
import org.kde.plasma.private.brightnesscontrolplugin

Item {
    id: source
    readonly property alias displays: list.model
    readonly property int count: list.count
    readonly property bool available: control.isBrightnessAvailable && !!main
    property var main: null          // the screen of the laptop, or the first one
    readonly property real level: main ? main.level : 0

    function setLevel(display, level) {
        // 0 can turn the backlight off
        control.setBrightness(display.displayName, Math.max(1, Math.round(level * display.maxBrightness)));
    }
    function choose() {
        let found = null;
        for (let i = 0; i < list.count; ++i) {
            const display = list.objectAt(i);
            if (display && (!found || (display.isInternal && !found.isInternal))) found = display;
        }
        main = found;
    }

    ScreenBrightnessControl { id: control; isSilent: true }
    Instantiator {
        id: list
        model: control.displays
        delegate: QtObject {
            required property string displayName
            required property string label
            required property bool isInternal
            required property int brightness
            required property int maxBrightness
            readonly property real level: maxBrightness > 0 ? brightness / maxBrightness : 0
        }
        onObjectAdded: Qt.callLater(source.choose)
        onObjectRemoved: Qt.callLater(source.choose)
    }
}

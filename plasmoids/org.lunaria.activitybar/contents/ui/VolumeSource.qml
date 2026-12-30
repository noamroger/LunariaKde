// Default output volume from Plasma's audio applet library (plasma-pa).
// Loaded through a Loader: when plasma-pa is missing, the icon is hidden.
import QtQuick
import org.kde.plasma.private.volume

QtObject {
    readonly property var sink: PreferredDevice.sink
    readonly property bool available: !!sink && sink.name !== "auto_null"
    readonly property bool muted: !sink || sink.muted
    readonly property real level: sink ? sink.volume / PulseAudio.NormalVolume : 0
    readonly property int percent: Math.round(level * 100)
    readonly property string iconName: iconFor(level, muted)

    function iconFor(level, muted) {
        return muted || level <= 0.004 ? "audio-volume-muted-symbolic"
            : level < 0.34 ? "audio-volume-low-symbolic"
            : level < 0.67 ? "audio-volume-medium-symbolic" : "audio-volume-high-symbolic";
    }
    function toggleMute() { if (sink) sink.muted = !sink.muted; }
    // "target": a device or the sound of an app
    function setLevel(target, level) {
        if (!target) return;
        target.volume = Math.round(level * PulseAudio.NormalVolume);
        if (level > 0 && target.muted) target.muted = false;
    }
    function step(direction) {
        if (available) setLevel(sink, Math.max(0, Math.min(1, level + direction * 0.05)));
    }
}

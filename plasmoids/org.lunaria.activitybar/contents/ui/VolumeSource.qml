// Default output volume from Plasma's audio applet library (plasma-pa).
// Loaded through a Loader: when plasma-pa is missing, the icon is hidden.
import QtQuick
import org.kde.plasma.private.volume

QtObject {
    readonly property var sink: PreferredDevice.sink
    readonly property bool available: !!sink
    readonly property bool muted: !sink || sink.muted
    readonly property int percent: sink ? Math.round(sink.volume / PulseAudio.NormalVolume * 100) : 0
    readonly property string iconName: !sink ? "audio-volume-muted-symbolic"
        : (muted || percent <= 0) ? "audio-volume-muted-symbolic"
        : percent < 34 ? "audio-volume-low-symbolic"
        : percent < 67 ? "audio-volume-medium-symbolic" : "audio-volume-high-symbolic"
    function toggleMute() { if (sink) sink.muted = !sink.muted; }
}

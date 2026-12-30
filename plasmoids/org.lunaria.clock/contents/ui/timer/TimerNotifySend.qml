// Announces the end of the timer where KDE's QML module for notifications is
// not installed.
import QtQuick
import org.kde.plasma.plasma5support as P5Support

P5Support.DataSource {
    engine: "executable"
    function send(title, body) {
        const quote = (s) => "'" + s.replace(/'/g, "'\\''") + "'";
        connectSource("notify-send -u critical -i chronometer " + quote(title) + " " + quote(body));
    }
    function dismiss() {}
    onNewData: (source) => disconnectSource(source)
}

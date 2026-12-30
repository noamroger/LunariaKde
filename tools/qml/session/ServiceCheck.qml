// Asks a system service whether it is awake, without waiting for the answer.
// Plasma's battery and network libraries do wait, up to 25 seconds per call: a
// frozen service would block the password field. Load it with a Loader: before
// Plasma 6.2 it fails, and the icon only does not appear.
import QtQuick
import org.kde.plasma.workspace.dbus as DBus

Item {
    property string service
    property bool answers: false
    property var reply: null            // kept until the answer comes
    Component.onCompleted: {
        reply = DBus.SystemBus.asyncCall({
            service: service, path: "/", iface: "org.freedesktop.DBus.Peer", member: "Ping", arguments: []
        });
        reply.finished.connect(() => { answers = !reply.isError; });
    }
}

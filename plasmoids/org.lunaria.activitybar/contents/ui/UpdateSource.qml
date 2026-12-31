// Announces a new version of Lunaria. settings/lunaria-settings.sh decides when
// to ask GitHub, once a day, and names each version only once.
import QtQuick
import org.kde.notification
import "place.js" as Place

Item {
    id: updates
    property var run: null       // run(command, done), from main.qml
    property string version: ""
    readonly property string script: "'" + Place.home.replace(/'/g, "'\\''") + "/settings/lunaria-settings.sh'"

    function check() {
        if (!run) return;
        run(script + " news", found => {
            if (!/^[0-9.]+$/.test(found)) return;
            version = found;
            notification.sendEvent();
        });
    }
    // the first one leaves the network the time to connect after a login
    Timer { interval: 120000; running: true; onTriggered: updates.check() }
    Timer { interval: 3600000; running: true; repeat: true; onTriggered: updates.check() }

    function showNotes() {
        Qt.openUrlExternally("https://github.com/noamroger/LunariaKde/releases/tag/v" + version);
    }
    Notification {
        id: notification
        componentName: "lunaria_updates"
        eventId: "newVersion"
        iconName: "lunaria-settings"
        title: i18n("Lunaria %1 is available", updates.version)
        text: i18n("The update opens a terminal and keeps all your choices.")
        flags: Notification.Persistent   // stays until it is seen
        autoDelete: false
        defaultAction: NotificationAction {
            label: i18n("What's new")
            onActivated: updates.showNotes()
        }
        actions: [
            NotificationAction {
                label: i18nc("@action:button", "Update")
                // when it cannot start, Lunaria Settings says why
                onActivated: updates.run(updates.script + " update || plasmawindowed org.lunaria.settings")
            },
            NotificationAction {
                label: i18n("What's new")
                onActivated: updates.showNotes()
            }
        ]
    }
}

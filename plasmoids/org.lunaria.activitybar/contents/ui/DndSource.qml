// "Do not disturb" state from Plasma's notification library.
import QtQuick
import org.kde.notificationmanager as NotificationManager

QtObject {
    id: src
    property var settings: NotificationManager.Settings {}
    // re-evaluated every minute so a timed "do not disturb" ends on time
    property date now: new Date()
    property var timer: Timer { interval: 60000; running: true; repeat: true; onTriggered: src.now = new Date() }
    readonly property bool active: NotificationManager.Server.inhibited
        || (!!settings.notificationsInhibitedUntil && settings.notificationsInhibitedUntil > now)
    function toggle() {
        if (active) {
            settings.notificationsInhibitedUntil = undefined;
            settings.revokeApplicationInhibitions();
        } else {
            const until = new Date();
            until.setFullYear(until.getFullYear() + 1);   // until turned off
            settings.notificationsInhibitedUntil = until;
        }
        settings.save();
        now = new Date();
    }
}

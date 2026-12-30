// Announces the end of the timer: contents/notify/lunaria_clock.notifyrc gives
// it a sound and its place in System Settings > Notifications.
import QtQuick
import org.kde.notification

Item {
    function send(title, body) {
        notification.title = title;
        notification.text = body;
        notification.sendEvent();
    }
    function dismiss() { notification.close(); }
    Notification {
        id: notification
        componentName: "lunaria_clock"
        eventId: "timerFinished"
        iconName: "chronometer"
        urgency: Notification.CriticalUrgency   // stays until it is seen
        flags: Notification.Persistent
        autoDelete: false
    }
}

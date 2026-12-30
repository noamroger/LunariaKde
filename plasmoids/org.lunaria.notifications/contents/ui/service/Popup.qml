// One notification on the desktop: a glass card in a window of its own, so
// KWin blurs what is behind it. Service.qml creates and places them.
import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.notificationmanager as NotificationManager
import ".."
import "../lunaria"

PlasmaCore.Dialog {
    id: popup
    required property int index
    required property var model
    // kept for the moment the row is already gone
    property var notificationId
    readonly property bool job: model.type === NotificationManager.Notifications.JobType
    readonly property bool running: job && model.jobState !== NotificationManager.Notifications.JobStateStopped
    readonly property bool inCenter: job || Service.inHistory(model)
    readonly property var modelIndex: Service.popups.index(index, 0)

    readonly property bool critical: model.urgency === NotificationManager.Notifications.CriticalUrgency
    type: critical ? PlasmaCore.Dialog.CriticalNotification : PlasmaCore.Dialog.Notification
    location: PlasmaCore.Types.Floating
    // it takes the keyboard only to type a reply or copy text
    flags: card.replying || hover.pressedInside ? 0 : Qt.WindowDoesNotAcceptFocus
    hideOnWindowDeactivate: false
    visible: false

    // the stack closes up smoothly when a card leaves
    property bool placed: false
    property real targetY: 0
    property NumberAnimation glide: NumberAnimation {
        target: popup; property: "targetY"
        duration: Theme.durationResize; easing.type: Easing.OutCubic
    }
    onTargetYChanged: popup.y = Math.round(targetY)
    function moveTo(x, y) {
        popup.x = x;
        if (placed && visible) {
            if (glide.to !== y || !glide.running) {
                glide.stop();
                glide.from = popup.y;
                glide.to = y;
                glide.start();
            }
        } else {
            glide.stop();
            targetY = y;
            popup.y = y;
        }
        placed = true;
    }

    // -------------------------------------------------------------- timeout
    // A link to a file leaves more time to grab it
    readonly property int normalTimeout: Service.settings.popupTimeout + (model.urls && model.urls.length > 0 ? 5000 : 0)
    // running jobs stay, or go to the center after a while (System Settings)
    readonly property int timeout: running ? (Service.settings.permanentJobPopups ? 0 : normalTimeout)
                                           : model.timeout === -1 ? normalTimeout : model.timeout
    onTimeoutChanged: Service.arrange()     // a finished copy starts to count
    property Timer timer: Timer {
        interval: Math.max(1, popup.timeout)
        running: popup.visible && popup.timeout > 0 && !hover.hovered && !card.busy
        onTriggered: popup.tuck()
    }
    // an update (new text, finished job) gives it its full time again
    readonly property var updated: model.updated
    onUpdatedChanged: if (timer.running) timer.restart()

    // leaves the desktop, stays in the notification center
    function tuck() {
        const n = popup.model;
        const actions = n.hasDefaultAction || n.hasReplyAction || (n.actionNames && n.actionNames.length > 0)
                     || !!n.configureActionLabel;
        if (popup.running) {
            n.dismissed = true;
        } else if (n.resident || (actions && !n.transient)) {
            // out of sight, but its buttons still work in the center
            n.expired = true;
        } else {
            Service.popups.expire(popup.modelIndex);
        }
    }

    mainItem: NotificationCard {
        id: card
        width: Service.popupWidth
        height: implicitHeight
        n: popup.model
        manager: Service.popups
        modelIndex: popup.modelIndex
        timeLeft: Service.settings.showPopupTimeout !== false && countdown.running ? popup.remaining : -1
        onFocusWanted: popup.requestActivate()
        onHideRequested: popup.tuck()

        HoverHandler {
            id: hover
            property bool pressedInside: false
            onHoveredChanged: {
                if (hovered) {
                    popup.model.read = true;
                } else {
                    pressedInside = false;
                }
            }
        }
        TapHandler { onPressedChanged: if (pressed) hover.pressedInside = true; gesturePolicy: TapHandler.DragThreshold }

        // slides in from the side
        property real reveal: 1
        opacity: reveal
        transform: Translate { x: (1 - card.reveal) * Kirigami.Units.gridUnit * 2 }
        NumberAnimation { id: intro; target: card; property: "reveal"; from: 0; to: 1; duration: Theme.durationReveal; easing.type: Easing.OutCubic }
    }
    onVisibleChanged: if (visible) intro.restart()

    // what is left of the time, drawn around the close button
    property real remaining: 1
    property NumberAnimation countdown: NumberAnimation {
        target: popup; property: "remaining"
        from: 1; to: 0
        duration: timer.interval
        running: popup.timer.running && Kirigami.Units.longDuration > 1
    }

    Component.onCompleted: {
        notificationId = model.notificationId;
        if (Service.dnd) {
            model.wasAddedDuringInhibition = false;   // shown now: not "missed"
        }
        if (!job && model.desktopEntry && !model.notifyRcName) {
            // makes the app appear in the notification settings
            Service.settings.registerKnownApplication(model.desktopEntry);
            Service.settings.save();
        }
        // the timer above replaces the library's, which knows nothing of hovering
        Service.popups.stopTimeout(popup.modelIndex);
    }
}

// Notification popups and "Do not disturb", shared by every notification ring
// (one per bar): a singleton, so a popup is never shown twice.
//
// It takes over from Plasma's own notification applet, which the installer
// removes from the system tray. If that applet is there all the same (the user
// turned it back on, or the settings could not be changed), this service stays
// quiet and Plasma's popups are used: exactly one of the two is ever active.
pragma Singleton
import QtQuick
import QtQuick.Window
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.notificationmanager as NotificationManager
import org.kde.taskmanager as TaskManager

QtObject {
    id: service

    // ------------------------------------------------------------ the rings
    property var rings: []
    readonly property var ring: rings.length > 0 ? rings[0] : null
    readonly property var containment: ring ? ring.plasmoid.containment : null
    readonly property bool centerOpen: rings.some(r => r.expanded)

    function adopt(item) {
        // prefer the bar of the main screen
        rings = rings.concat([item]).sort((a, b) =>
            (a.plasmoid.containment?.screen ?? 99) - (b.plasmoid.containment?.screen ?? 99));
    }
    function forget(item) {
        rings = rings.filter(r => r !== item);
    }

    // Plasma's own applet, in the bar or in its system tray (which is a
    // containment of its own; on Plasma 6.0 to 6.4, behind internalSystray)
    readonly property string stockApplet: "org.kde.plasma.notifications"
    function hasStock(parent) {
        const applets = parent && parent.applets ? parent.applets : [];
        for (let i = 0; i < applets.length; ++i) {
            const a = applets[i];
            if (!a) {
                continue;
            }
            if (a.pluginName === stockApplet || hasStock(a)
                || (a.internalSystray && hasStock(a.internalSystray.plasmoid))) {
                return true;
            }
        }
        return false;
    }
    readonly property bool stockActive: rings.some(r => hasStock(r.plasmoid.containment))
    readonly property bool active: ring !== null && !stockActive

    // ------------------------------------------------------- do not disturb
    property NotificationManager.Settings settings: NotificationManager.Settings {}
    property date now: new Date()
    property Timer clock: Timer {
        interval: 15000; running: true; repeat: true
        onTriggered: service.now = new Date()
    }
    // hours and minutes as in the bar: some languages add the seconds
    readonly property string timeFormat: Qt.locale().timeFormat(Locale.ShortFormat).replace(/[:.]ss/, "")
    readonly property var dndUntil: settings.notificationsInhibitedUntil
    readonly property bool dndTimed: !!dndUntil && !isNaN(dndUntil.getTime()) && dndUntil > now
    readonly property bool dnd: NotificationManager.Server.valid
        && (dndTimed || settings.notificationsInhibitedByApplication === true
            || (settings.inhibitNotificationsWhenScreensMirrored === true && settings.screensMirrored === true)
            || (settings.inhibitNotificationsWhenFullscreen === true && settings.fullscreenFocused === true))
    // "until I turn it off" is stored as a date in a year
    readonly property bool dndForever: dndTimed && dndUntil - now > 100 * 24 * 3600 * 1000

    function setDnd(until) {
        settings.notificationsInhibitedUntil = until;
        settings.save();
        now = new Date();
    }
    function startDnd() {
        const until = new Date();
        until.setFullYear(until.getFullYear() + 1);
        setDnd(until);
    }
    function stopDnd() {
        settings.revokeApplicationInhibitions();
        if (settings.fullscreenFocused !== undefined) {
            settings.fullscreenFocused = false;
        }
        settings.screensMirrored = false;
        setDnd(undefined);
    }
    function toggleDnd() { if (dnd) stopDnd(); else startDnd(); }

    function applyDnd() {
        if (!active) {
            return;
        }
        NotificationManager.Server.inhibited = dnd;
        muteSounds();
    }
    onActiveChanged: applyDnd()
    onDndChanged: {
        applyDnd();
        if (active && !dnd) {
            showMissed();
        }
    }
    // one card that says how many notifications were kept silent
    function showMissed() {
        // Plasma 6.3 and older take no argument and ignore these
        popups.showInhibitionSummary(settings.lowPriorityHistory ? NotificationManager.Notifications.LowUrgency
                                                                 : NotificationManager.Notifications.NormalUrgency,
                                     settings.historyBlacklistedApplications, settings.historyBlacklistedServices);
    }
    property Loader sound: Loader {
        source: "SoundMute.qml"
        onLoaded: service.muteSounds()
    }
    property Connections soundStream: Connections {
        target: service.sound.item
        function onStreamChanged() { service.muteSounds(); }
    }
    // unmutes only what it muted itself: the flag is kept in the settings
    function muteSounds() {
        const stream = sound.item ? sound.item.stream : null;
        if (!active || !stream) {
            return;
        }
        if (dnd && !stream.muted) {
            settings.notificationSoundsInhibited = true;
            stream.setMuted(true);
            settings.save();
        } else if (!dnd && settings.notificationSoundsInhibited) {
            stream.setMuted(false);
            settings.notificationSoundsInhibited = false;
            settings.save();
        }
    }

    // --------------------------------------------------------------- popups
    // The others wait for their turn. Cards that stay (urgent ones, copies) are
    // counted apart, so they cannot keep new notifications from showing.
    readonly property int maxShown: 4
    readonly property int maxStaying: 3
    readonly property int popupWidth: Kirigami.Units.gridUnit * 20
    readonly property int edge: Kirigami.Units.largeSpacing
    readonly property int gap: Kirigami.Units.largeSpacing
    property int waiting: 0

    signal showCenterRequested()

    property NotificationManager.Notifications popups: NotificationManager.Notifications {
        limit: 20
        showExpired: false
        showDismissed: false
        showJobs: service.settings.jobsInNotifications
        sortMode: NotificationManager.Notifications.SortByTypeAndUrgency
        sortOrder: Qt.AscendingOrder
        groupMode: NotificationManager.Notifications.GroupDisabled
        blacklistedDesktopEntries: service.settings.popupBlacklistedApplications
        blacklistedNotifyRcNames: service.settings.popupBlacklistedServices
        whitelistedDesktopEntries: service.dnd ? service.settings.doNotDisturbPopupWhitelistedApplications : []
        whitelistedNotifyRcNames: service.dnd ? service.settings.doNotDisturbPopupWhitelistedServices : []
        showAddedDuringInhibition: false
        window: service.ring ? service.ring.Window.window : null
        urgencies: {
            let u = 0;
            if (!service.dnd || service.settings.criticalPopupsInDoNotDisturbMode) {
                u |= NotificationManager.Notifications.CriticalUrgency;
            }
            if (!service.dnd) {
                u |= NotificationManager.Notifications.NormalUrgency;
                if (service.settings.lowPriorityPopups) {
                    u |= NotificationManager.Notifications.LowUrgency;
                }
            }
            return u;
        }
    }
    property Connections popupsConnections: Connections {
        target: service.popups
        ignoreUnknownSignals: true
        // the button of the "missed notifications" card
        function onShowNotificationsRequested() { service.showCenterRequested(); }
    }

    property Instantiator cards: Instantiator {
        model: service.popups
        active: service.active
        delegate: Popup {
            onHeightChanged: service.arrange()
        }
        onObjectAdded: (index, object) => {
            if (service.centerOpen && object.inCenter) {
                Qt.callLater(object.tuck);
            }
            service.arrange();
            if (typeof service.popups.playSoundHint === "function") {
                service.popups.playSoundHint(service.popups.index(index, 0));
            }
        }
        onObjectRemoved: (index, object) => {
            // it may be gone because of a filter: the library takes over its timeout
            service.popups.startTimeout(object.notificationId);
            service.arrange();
        }
    }
    property MorePill morePill: MorePill {
        count: service.waiting
        onClicked: service.showCenterRequested()
    }

    // A click on a notification without an action of its own brings up the
    // window of its app, when there is one.
    property TaskManager.TasksModel tasks: TaskManager.TasksModel {
        groupMode: TaskManager.TasksModel.GroupDisabled
    }
    function windowOf(desktopEntry) {
        let best = null, highest = -1;
        for (let i = 0; desktopEntry && i < tasks.count; ++i) {
            const idx = tasks.index(i, 0);
            if (tasks.data(idx, TaskManager.AbstractTasksModel.AppId) === desktopEntry + ".desktop") {
                const order = tasks.data(idx, TaskManager.AbstractTasksModel.StackingOrder) ?? 0;
                if (order > highest) {
                    highest = order;
                    best = idx;
                }
            }
        }
        return best;
    }
    function canActivate(desktopEntry) { return windowOf(desktopEntry) !== null; }
    function activateApp(desktopEntry) {
        const idx = windowOf(desktopEntry);
        if (idx) {
            tasks.requestActivate(idx);
        }
        return idx !== null;
    }

    // The center shows every notification: popups on top would be the same ones
    // twice. They leave when it opens, except those it does not keep.
    onCenterOpenChanged: {
        if (centerOpen) {
            if (typeof popups.hideInhibitionSummary === "function") {
                popups.hideInhibitionSummary();
            }
            for (let i = cards.count - 1; i >= 0; --i) {
                const card = cards.objectAt(i);
                if (card && card.inCenter) {
                    card.tuck();
                }
            }
        }
        arrange();
    }

    // KDE keeps notifications of unknown origin ("@other": scripts, some apps)
    // out of the history. Here they stay: a card missed is not lost.
    readonly property var hiddenFromHistory: (settings.historyBlacklistedApplications || []).filter(a => a !== "@other")
    function inHistory(n) {
        return !n.transient && !hiddenFromHistory.includes(n.desktopEntry)
            && !(settings.historyBlacklistedServices || []).includes(n.notifyRcName)
            && (n.urgency !== NotificationManager.Notifications.LowUrgency || settings.lowPriorityHistory);
    }

    // ------------------------------------------------------------- placement
    readonly property rect area: {
        const c = containment;
        if (!c) {
            return Qt.rect(0, 0, -1, -1);
        }
        return Qt.rect(c.screenGeometry.x + c.availableScreenRect.x, c.screenGeometry.y + c.availableScreenRect.y,
                       c.availableScreenRect.width, c.availableScreenRect.height);
    }
    onAreaChanged: arrange()
    onPlaceChanged: arrange()

    // corner chosen in System Settings; "near the widget" is the bar's side,
    // at the end where the ring is
    readonly property int place: {
        const S = NotificationManager.Settings;
        switch (settings.popupPosition) {
        case S.TopLeft: return Qt.AlignTop | Qt.AlignLeft;
        case S.TopCenter: return Qt.AlignTop | Qt.AlignHCenter;
        case S.TopRight: return Qt.AlignTop | Qt.AlignRight;
        case S.BottomLeft: return Qt.AlignBottom | Qt.AlignLeft;
        case S.BottomCenter: return Qt.AlignBottom | Qt.AlignHCenter;
        case S.BottomRight: return Qt.AlignBottom | Qt.AlignRight;
        }
        const at = ring ? ring.plasmoid.location : PlasmaCore.Types.BottomEdge;
        return (at === PlasmaCore.Types.TopEdge ? Qt.AlignTop : Qt.AlignBottom)
             | (at === PlasmaCore.Types.LeftEdge ? Qt.AlignLeft : Qt.AlignRight);
    }

    // another popup of the bar (calendar, music...) open where the cards go
    readonly property QtObject obstacle: ring && ring.plasmoid.focussedPlasmaDialog !== undefined
        ? ring.plasmoid.focussedPlasmaDialog : null
    onObstacleChanged: arrange()
    property Connections obstacleConnections: Connections {
        target: service.obstacle
        ignoreUnknownSignals: true
        function onVisibleChanged() { service.arrange(); }
        function onYChanged() { service.arrange(); }
        function onHeightChanged() { service.arrange(); }
    }

    function arrange() { arranger.restart(); }
    property Timer arranger: Timer { interval: 0; onTriggered: service.arrangeNow() }
    function arrangeNow() {
        if (area.width <= 0 || area.height <= 0) {
            return;
        }
        const top = place & Qt.AlignTop;
        const o = obstacle;
        // y of the next card: its top when stacking down, its bottom when stacking up
        let y = top ? area.y + edge : area.y + area.height - edge;
        function put(win) {
            const x = place & Qt.AlignHCenter ? area.x + (area.width - win.width) / 2
                    : place & Qt.AlignLeft ? area.x + edge : area.x + area.width - edge - win.width;
            let cy = top ? y : y - win.height;
            if (o && o.visible && !(o instanceof Popup) && x < o.x + o.width && o.x < x + win.width
                && cy < o.y + o.height && o.y < cy + win.height) {
                cy = top ? o.y + o.height + gap : o.y - gap - win.height;
            }
            win.moveTo(Math.round(x), Math.round(cy));
            y = top ? cy + win.height + gap : cy - gap;
        }
        let shown = 0, staying = 0, hidden = 0, full = false;
        for (let i = 0; i < cards.count; ++i) {
            const card = cards.objectAt(i);
            if (!card) {
                continue;
            }
            const room = top ? area.y + area.height * 0.85 - y : y - (area.y + area.height * 0.15);
            const stays = card.timeout <= 0;
            const fits = shown + staying === 0 || room > card.height;
            if (centerOpen && card.inCenter) {
                card.visible = false;
                continue;
            }
            const show = fits && (stays ? staying < maxStaying : !full && shown < maxShown);
            if (show) {
                put(card);
                if (stays) ++staying; else ++shown;
            } else {
                ++hidden;
                full = full || !stays;     // first come, first shown
            }
            card.visible = show;
        }
        waiting = hidden;
        if (waiting > 0) {
            put(morePill);
        }
        morePill.visible = waiting > 0;
    }
}

// Lunaria Notifications: the ring with the number of unread notifications at
// the right end of the taskbar, the notification center it opens, and the
// popups on the desktop (service/), which replace Plasma's.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCMUtils
import org.kde.notificationmanager as NotificationManager
import "lunaria"
import "service"

PlasmoidItem {
    id: root

    NotificationManager.Notifications {
        id: pastModel
        showExpired: true
        showDismissed: true
        showJobs: Service.settings.jobsInNotifications
        sortMode: NotificationManager.Notifications.SortByDate
        sortOrder: Qt.DescendingOrder
        groupMode: NotificationManager.Notifications.GroupApplicationsFlat
        groupLimit: 2
        expandUnread: true
        blacklistedDesktopEntries: Service.hiddenFromHistory
        blacklistedNotifyRcNames: Service.settings.historyBlacklistedServices
        urgencies: NotificationManager.Notifications.NormalUrgency
                 | NotificationManager.Notifications.CriticalUrgency
                 | (Service.settings.lowPriorityHistory ? NotificationManager.Notifications.LowUrgency : 0)
        // read once the center has been opened
        lastRead: Plasmoid.configuration.lastRead ? new Date(Plasmoid.configuration.lastRead) : new Date(0)
        Component.onCompleted: {
            // Plasma 6.4+: apps kept out of the history show there all the
            // same when "Do not disturb" silenced them
            if (pastModel.ignoreBlacklistDuringInhibition !== undefined) {
                pastModel.ignoreBlacklistDuringInhibition = true;
            }
        }
    }
    readonly property int unread: pastModel.unreadNotificationsCount
    readonly property int jobs: pastModel.activeJobsCount
    readonly property bool dnd: Service.dnd

    function markRead() {
        Plasmoid.configuration.lastRead = new Date().toISOString();
    }
    // what arrives while the center is open is read there
    onUnreadChanged: {
        if (root.expanded && unread > 0) {
            Qt.callLater(markRead);
        }
    }
    onExpandedChanged: {
        markRead();
        if (!root.expanded) {
            pastModel.collapseAllGroups();
        }
    }

    Component.onCompleted: Service.adopt(root)
    Component.onDestruction: Service.forget(root)
    Connections {
        target: Service
        function onShowCenterRequested() {
            if (Service.ring === root) {
                root.expanded = true;
            }
        }
    }

    Plasmoid.icon: "preferences-desktop-notification-bell"
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: i18n("Do Not Disturb")
            icon.name: "notifications-disabled-symbolic"
            checkable: true
            checked: root.dnd
            onTriggered: Service.toggleDnd()
        },
        PlasmaCore.Action {
            text: i18n("Notification Settings…")
            icon.name: "configure-symbolic"
            onTriggered: KCMUtils.KCMLauncher.openSystemSettings("kcm_notifications")
        }
    ]
    preferredRepresentation: compactRepresentation
    toolTipMainText: i18n("Notifications")
    toolTipSubText: [
        root.jobs > 0 ? i18np("%1 task in progress", "%1 tasks in progress", root.jobs) : "",
        root.unread > 0 ? i18np("%1 unread notification", "%1 unread notifications", root.unread)
                        : i18n("No unread notifications"),
        root.dnd ? i18n("Do not disturb is on") : ""
    ].filter(t => t !== "").join("\n")

    compactRepresentation: MouseArea {
        id: compact
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        // LunariaOS only shows the ring when there is something to read. With
        // nothing new it turns into a discreet bell: past notifications and
        // "Do not disturb" stay one click away.
        readonly property bool ringShown: root.unread > 0 || root.dnd || root.jobs > 0
        Layout.minimumWidth: ring.width + Kirigami.Units.gridUnit * 1.2
        Layout.preferredWidth: Layout.minimumWidth
        Layout.maximumWidth: Layout.minimumWidth
        onClicked: mouse => {
            if (mouse.button === Qt.MiddleButton) {
                Service.toggleDnd();
            } else {
                root.expanded = !root.expanded;
            }
        }
        Accessible.role: Accessible.Button
        Accessible.name: root.toolTipMainText
        Accessible.description: root.toolTipSubText
        Accessible.onPressAction: root.expanded = !root.expanded

        OwnHighlight { expanded: root.expanded }

        Rectangle {
            id: ring
            // a clear gap after the clock, the ring near the bar's end
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            anchors.rightMargin: Kirigami.Units.smallSpacing
            width: Math.round(Math.min(compact.height * 0.56, Kirigami.Units.gridUnit * 1.5)); height: width
            radius: width / 2
            color: compact.containsMouse || root.expanded ? Qt.rgba(1, 1, 1, 0.14) : "transparent"
            border.width: compact.ringShown ? Math.max(1.5, width / 14) : 0
            border.color: Qt.rgba(1, 1, 1, root.jobs > 0 && !root.dnd ? 0.3 : 0.92)
            scale: compact.pressed ? 0.9 : 1
            Behavior on scale { NumberAnimation { duration: Theme.durationPress } }
            Behavior on color { ColorAnimation { duration: Theme.durationHover } }

            // a copy or a download in progress fills the ring
            ProgressRing {
                anchors.fill: parent
                visible: root.jobs > 0 && !root.dnd
                value: pastModel.jobsPercentage / 100
                thickness: ring.border.width
            }
            Kirigami.Icon {
                anchors.centerIn: parent
                visible: !root.dnd && root.unread === 0
                width: Math.round(ring.width * (root.jobs > 0 ? 0.55 : 0.72)); height: width
                source: root.jobs > 0 ? "download-symbolic" : "notifications-symbolic"
                fallback: "preferences-desktop-notification-bell"
                color: Theme.glassText
                opacity: root.jobs > 0 ? 1 : 0.75
                isMask: true
            }
            PlasmaComponents.Label {
                anchors.centerIn: parent
                visible: !root.dnd && root.unread > 0
                text: root.unread > 99 ? "99" : root.unread
                color: Theme.glassText
                font.weight: Font.DemiBold
                font.pixelSize: Math.round(ring.width * 0.52)
            }
            // "Do not disturb": a bar across the ring
            Rectangle {
                anchors.centerIn: parent
                visible: root.dnd
                width: ring.width * 0.5; height: Math.max(2, ring.width / 9)
                radius: height / 2
                color: Theme.glassText
            }
        }
    }

    fullRepresentation: Center {
        history: pastModel
        shown: root.expanded
    }
}

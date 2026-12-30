// Lunaria Notifications: the ring with the number of unread notifications at
// the right end of the LunariaOS taskbar, and a glass notification center
// (history, "Do not disturb", "Clear all") when clicked. Notification popups
// themselves stay with Plasma's notification applet in the system tray.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami
import org.kde.notificationmanager as NotificationManager
import "lunaria"

PlasmoidItem {
    id: root

    NotificationManager.Settings { id: settings }
    NotificationManager.Notifications {
        id: history
        showExpired: true
        showDismissed: true
        showJobs: false
        showNotifications: true
        groupMode: NotificationManager.Notifications.GroupDisabled
        sortMode: NotificationManager.Notifications.SortByDate
        sortOrder: Qt.DescendingOrder
        urgencies: NotificationManager.Notifications.LowUrgency
                 | NotificationManager.Notifications.NormalUrgency
                 | NotificationManager.Notifications.CriticalUrgency
        // read once the center has been opened
        lastRead: Plasmoid.configuration.lastRead ? new Date(Plasmoid.configuration.lastRead) : new Date(0)
    }
    readonly property int unread: history.unreadNotificationsCount

    property date now: new Date()
    Timer { interval: 60000; running: true; repeat: true; onTriggered: root.now = new Date() }
    readonly property bool dnd: NotificationManager.Server.inhibited
        || (!!settings.notificationsInhibitedUntil && settings.notificationsInhibitedUntil > now)
    function toggleDnd() {
        if (dnd) {
            settings.notificationsInhibitedUntil = undefined;
            settings.revokeApplicationInhibitions();
        } else {
            const until = new Date();
            until.setFullYear(until.getFullYear() + 1);
            settings.notificationsInhibitedUntil = until;
        }
        settings.save();
        now = new Date();
    }
    function markRead() {
        Plasmoid.configuration.lastRead = new Date().toISOString();
    }
    function clearAll() {
        history.clear(NotificationManager.Notifications.ClearExpired);
        for (let i = history.count - 1; i >= 0; --i) {
            history.close(history.index(i, 0));
        }
    }
    onExpandedChanged: if (expanded) markRead()

    Plasmoid.icon: "preferences-desktop-notification-bell"
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: compactRepresentation
    toolTipMainText: i18n("Notifications")
    toolTipSubText: root.unread > 0 ? i18np("%1 unread notification", "%1 unread notifications", root.unread)
                                    : (root.dnd ? i18n("Do not disturb") : i18n("No unread notifications"))

    compactRepresentation: MouseArea {
        id: compact
        hoverEnabled: true
        // like LunariaOS, the ring only shows when there is something to read
        // (or while "Do not disturb" is on)
        readonly property bool shown: root.unread > 0 || root.dnd || root.expanded
        Layout.minimumWidth: shown ? ring.width + Kirigami.Units.gridUnit * 1.2 : 0
        Layout.preferredWidth: Layout.minimumWidth
        Layout.maximumWidth: Layout.minimumWidth
        enabled: shown
        onClicked: root.expanded = !root.expanded

        Rectangle {
            id: ring
            // a clear gap after the clock, the ring near the bar's end
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            anchors.rightMargin: Kirigami.Units.smallSpacing
            visible: compact.shown
            width: Math.round(Math.min(compact.height * 0.56, Kirigami.Units.gridUnit * 1.5)); height: width
            radius: width / 2
            color: compact.containsMouse || root.expanded ? Qt.rgba(1, 1, 1, 0.14) : "transparent"
            border.width: Math.max(1.5, width / 14)
            border.color: Qt.rgba(1, 1, 1, 0.92)
            scale: compact.pressed ? 0.9 : 1
            Behavior on scale { NumberAnimation { duration: 120 } }
            Behavior on color { ColorAnimation { duration: 150 } }

            PlasmaComponents.Label {
                anchors.centerIn: parent
                visible: !root.dnd
                text: root.unread > 99 ? "99" : root.unread
                color: "white"
                font.weight: Font.DemiBold
                font.pixelSize: Math.round(ring.width * 0.52)
            }
            // "Do not disturb": a bar across the ring
            Rectangle {
                anchors.centerIn: parent
                visible: root.dnd
                width: ring.width * 0.5; height: Math.max(2, ring.width / 9)
                radius: height / 2
                color: "white"
            }
        }
    }

    fullRepresentation: Item {
        id: full
        Layout.preferredWidth: Kirigami.Units.gridUnit * 22
        // grows with the list, like the LunariaOS clipboard and notification cards
        Layout.preferredHeight: Math.min(Kirigami.Units.gridUnit * 26,
            Math.max(Kirigami.Units.gridUnit * 9, list.contentHeight + Kirigami.Units.gridUnit * 4.5))
        Layout.minimumWidth: Layout.preferredWidth
        Layout.minimumHeight: Layout.preferredHeight
        Layout.maximumHeight: Layout.preferredHeight

        component SmallPill: Rectangle {
            id: sp
            property alias text: spLabel.text
            property alias iconName: spIcon.source
            property bool checked: false
            signal clicked()
            implicitWidth: spRow.implicitWidth + Kirigami.Units.largeSpacing * 1.6
            implicitHeight: Kirigami.Units.gridUnit * 1.5
            radius: height / 2
            color: checked ? Theme.accent : Qt.rgba(1, 1, 1, spMouse.containsMouse ? 0.14 : 0.05)
            border.width: 1
            border.color: checked ? Theme.accent : Qt.rgba(1, 1, 1, 0.24)
            Row {
                id: spRow
                anchors.centerIn: parent
                spacing: Kirigami.Units.smallSpacing
                Kirigami.Icon { id: spIcon; width: Kirigami.Units.iconSizes.small; height: width; color: "white"; isMask: true; anchors.verticalCenter: parent.verticalCenter }
                PlasmaComponents.Label { id: spLabel; color: "white"; font.pointSize: Kirigami.Theme.smallFont.pointSize * 1.1; anchors.verticalCenter: parent.verticalCenter }
            }
            MouseArea { id: spMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: sp.clicked() }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Kirigami.Units.smallSpacing
            spacing: Kirigami.Units.largeSpacing

            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing * 2
                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    text: i18n("Notifications")
                    color: "white"
                    font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.3
                    font.weight: Font.DemiBold
                }
                SmallPill {
                    iconName: "notifications-disabled-symbolic"
                    text: i18n("Do not disturb")
                    checked: root.dnd
                    onClicked: root.toggleDnd()
                }
                SmallPill {
                    visible: history.count > 0
                    iconName: "edit-delete-symbolic"
                    text: i18n("Clear all")
                    onClicked: root.clearAll()
                }
            }
            Rectangle { Layout.fillWidth: true; height: 1; color: Qt.rgba(1, 1, 1, 0.10) }

            ListView {
                id: list
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: Kirigami.Units.smallSpacing * 2
                model: history
                visible: count > 0
                delegate: Rectangle {
                    id: row
                    required property int index
                    required property var model
                    width: list.width
                    height: rowLayout.implicitHeight + Kirigami.Units.largeSpacing * 1.6
                    radius: 12
                    color: Qt.rgba(1, 1, 1, rowMouse.containsMouse ? 0.12 : 0.07)
                    border.width: 1
                    border.color: Qt.rgba(1, 1, 1, 0.08)
                    MouseArea {
                        id: rowMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: history.invokeDefaultAction(history.index(row.index, 0))
                    }
                    RowLayout {
                        id: rowLayout
                        anchors.fill: parent
                        anchors.margins: Kirigami.Units.largeSpacing * 0.8
                        spacing: Kirigami.Units.largeSpacing
                        Kirigami.Icon {
                            Layout.alignment: Qt.AlignTop
                            Layout.preferredWidth: Kirigami.Units.iconSizes.medium
                            Layout.preferredHeight: Layout.preferredWidth
                            source: row.model.iconName || row.model.applicationIconName || "preferences-desktop-notification-bell"
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1
                            RowLayout {
                                Layout.fillWidth: true
                                PlasmaComponents.Label {
                                    Layout.fillWidth: true
                                    text: row.model.summary || row.model.applicationName || ""
                                    color: "white"
                                    font.weight: Font.DemiBold
                                    elide: Text.ElideRight
                                }
                                PlasmaComponents.Label {
                                    text: row.model.created ? Qt.formatTime(row.model.created, "hh:mm") : ""
                                    color: Qt.rgba(1, 1, 1, 0.6)
                                    font.pointSize: Kirigami.Theme.smallFont.pointSize
                                }
                            }
                            PlasmaComponents.Label {
                                Layout.fillWidth: true
                                visible: text !== ""
                                text: row.model.body || ""
                                textFormat: Text.StyledText
                                color: Qt.rgba(1, 1, 1, 0.85)
                                wrapMode: Text.Wrap
                                maximumLineCount: 3
                                elide: Text.ElideRight
                            }
                        }
                        PlasmaComponents.ToolButton {
                            Layout.alignment: Qt.AlignTop
                            icon.name: "window-close-symbolic"
                            display: PlasmaComponents.AbstractButton.IconOnly
                            onClicked: history.close(history.index(row.index, 0))
                        }
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: list.count === 0
                spacing: Kirigami.Units.largeSpacing
                Item { Layout.fillHeight: true }
                Kirigami.Icon {
                    Layout.alignment: Qt.AlignHCenter
                    width: Kirigami.Units.iconSizes.large; height: width
                    source: "preferences-desktop-notification-bell"
                    color: Qt.rgba(1, 1, 1, 0.6)
                    isMask: true
                }
                PlasmaComponents.Label {
                    Layout.alignment: Qt.AlignHCenter
                    text: root.dnd ? i18n("Do not disturb is on") : i18n("No new notifications")
                    color: Qt.rgba(1, 1, 1, 0.75)
                }
                Item { Layout.fillHeight: true }
            }
        }
    }
}

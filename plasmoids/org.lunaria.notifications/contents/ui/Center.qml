// The notification center: running jobs and past notifications by app, and
// "Do not disturb" with its duration.
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCMUtils
import org.kde.plasma.components as PlasmaComponents
import org.kde.notificationmanager as NotificationManager
import "lunaria"
import "service"

GlassCard {
    id: center
    required property var history
    property bool choosing: false       // the durations are shown

    tint: Theme.glass
    tintStrength: 0.30
    Layout.preferredWidth: Kirigami.Units.gridUnit * 23
    Layout.minimumWidth: Layout.preferredWidth
    Layout.maximumWidth: Layout.preferredWidth
    // grows with the list
    Layout.preferredHeight: Math.min(Kirigami.Units.gridUnit * 32,
        Math.max(Kirigami.Units.gridUnit * 13, column.implicitHeight + list.contentHeight + Kirigami.Units.largeSpacing * 3 + 2))
    Layout.minimumHeight: Layout.preferredHeight
    Layout.maximumHeight: Layout.preferredHeight
    onShownChanged: if (!shown) choosing = false

    function clearAll() {
        history.clear(NotificationManager.Notifications.ClearExpired);
        // what is left still has working buttons; running jobs cannot be closed
        for (let i = history.count - 1; i >= 0; --i) {
            const idx = history.index(i, 0);
            if (history.data(idx, NotificationManager.Notifications.ClosableRole)
                || history.data(idx, NotificationManager.Notifications.IsGroupRole)) {
                history.close(idx);
            }
        }
    }

    ColumnLayout {
        id: page
        anchors.fill: parent
        anchors.margins: Kirigami.Units.largeSpacing
        spacing: Kirigami.Units.largeSpacing

        ColumnLayout {
            id: column
            Layout.fillWidth: true
            spacing: Kirigami.Units.largeSpacing

            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing * 1.5
                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    text: i18n("Notifications")
                    color: Theme.glassText
                    renderType: Text.QtRendering   // see NotificationCard
                    font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.3
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }
                CardButton {
                    visible: center.history.count > 0
                    text: i18n("Clear all")
                    onClicked: center.clearAll()
                }
                CardButton {
                    iconName: "configure-symbolic"
                    label: i18n("Notification settings")
                    onClicked: KCMUtils.KCMLauncher.openSystemSettings("kcm_notifications")
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: dndColumn.implicitHeight + Kirigami.Units.largeSpacing * 1.8
                radius: Theme.radiusCard
                color: Qt.rgba(1, 1, 1, 0.07)
                border.width: 1
                border.color: Qt.rgba(1, 1, 1, 0.08)
                ColumnLayout {
                    id: dndColumn
                    anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; margins: Kirigami.Units.largeSpacing }
                    spacing: Kirigami.Units.largeSpacing
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.largeSpacing
                        Kirigami.Icon {
                            Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                            Layout.preferredHeight: Layout.preferredWidth
                            source: "notifications-disabled-symbolic"
                            color: Theme.glassText
                            isMask: true
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0
                            PlasmaComponents.Label {
                                Layout.fillWidth: true
                                text: i18n("Do not disturb")
                                color: Theme.glassText
                                renderType: Text.QtRendering
                                font.weight: Font.Medium
                            }
                            PlasmaComponents.Label {
                                Layout.fillWidth: true
                                visible: text !== ""
                                elide: Text.ElideRight
                                font: Kirigami.Theme.smallFont
                                color: Qt.rgba(1, 1, 1, 0.65)
                                text: {
                                    if (!Service.dnd) {
                                        return "";
                                    }
                                    if (Service.dndTimed) {
                                        return Service.dndForever ? i18n("Until you turn it off")
                                            : i18n("Until %1", Service.dndUntil.toDateString() === Service.now.toDateString()
                                                ? Qt.formatTime(Service.dndUntil, Service.timeFormat)
                                                : Qt.locale().toString(Service.dndUntil, "ddd ") + Qt.formatTime(Service.dndUntil, Service.timeFormat));
                                    }
                                    const apps = NotificationManager.Server.inhibitionApplications;
                                    return apps && apps.length > 0 ? i18n("Turned on by %1", apps.join(", "))
                                                                   : i18n("Turned on automatically");
                                }
                            }
                        }
                        GlassSwitch {
                            checked: Service.dnd
                            label: i18n("Do not disturb")
                            onToggled: {
                                center.choosing = !Service.dnd;
                                Service.toggleDnd();
                            }
                        }
                    }
                    // right after turning it on: for how long
                    Flow {
                        Layout.fillWidth: true
                        visible: center.choosing && Service.dnd
                        spacing: Kirigami.Units.smallSpacing * 1.5
                        component Choice: CardButton {
                            property var until
                            onClicked: { Service.setDnd(until()); center.choosing = false; }
                        }
                        Choice {
                            text: i18n("1 hour")
                            until: () => new Date(Date.now() + 3600 * 1000)
                        }
                        Choice {
                            text: i18n("Until this evening")
                            visible: Service.now.getHours() < 17
                            until: () => { const d = new Date(); d.setHours(19, 0, 0, 0); return d; }
                        }
                        Choice {
                            text: i18n("Until tomorrow")
                            until: () => { const d = new Date(); d.setDate(d.getDate() + 1); d.setHours(8, 0, 0, 0); return d; }
                        }
                        Choice {
                            text: i18n("Always")
                            primary: true
                            until: () => { const d = new Date(); d.setFullYear(d.getFullYear() + 1); return d; }
                        }
                    }
                }
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: list.count > 0
            T.ScrollBar {
                id: bar
                anchors { left: parent.right; leftMargin: 1; top: parent.top; bottom: parent.bottom }
                orientation: Qt.Vertical
                width: Kirigami.Units.smallSpacing + 2
                visible: size < 1
                contentItem: Rectangle {
                    radius: width / 2
                    color: Qt.rgba(1, 1, 1, bar.pressed ? 0.5 : bar.hovered ? 0.4 : 0.22)
                }
            }
            ListView {
                id: list
                anchors.fill: parent
                clip: true
                spacing: Kirigami.Units.smallSpacing * 1.5
                model: center.history
                boundsBehavior: Flickable.StopAtBounds
                T.ScrollBar.vertical: bar

                remove: Transition { NumberAnimation { property: "opacity"; to: 0; duration: Theme.durationHover } }
                displaced: Transition { NumberAnimation { property: "y"; duration: Theme.durationResize; easing.type: Easing.OutCubic } }

                delegate: Item {
                    id: row
                    required property int index
                    required property var model
                    readonly property bool header: !!model.isGroup
                    readonly property var idx: center.history.index(index, 0)
                    // the last row shown of a group with more than that
                    readonly property int more: (model.groupChildrenCount || 0) - (model.expandedGroupChildrenCount || 0)
                    width: list.width
                    height: header ? head.implicitHeight : glass.height

                    RowLayout {
                        id: head
                        visible: row.header
                        width: parent.width
                        spacing: Kirigami.Units.smallSpacing * 1.5
                        Kirigami.Icon {
                            Layout.leftMargin: Kirigami.Units.smallSpacing
                            Layout.preferredWidth: Kirigami.Units.iconSizes.small
                            Layout.preferredHeight: Layout.preferredWidth
                            source: row.model.applicationIconName || "preferences-desktop-notification-bell"
                        }
                        PlasmaComponents.Label {
                            Layout.fillWidth: true
                            text: row.model.applicationName || ""
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                            color: Qt.rgba(1, 1, 1, 0.8)
                            font.weight: Font.Medium
                        }
                        CardButton {
                            implicitHeight: Math.round(Kirigami.Units.gridUnit * 1.35)
                            visible: row.header && (row.more > 0 || !!row.model.isGroupExpanded)
                            text: row.model.isGroupExpanded ? i18n("Show less") : i18n("%1 more", row.more)
                            onClicked: row.model.isGroupExpanded = !row.model.isGroupExpanded
                        }
                        CloseButton {
                            Layout.rightMargin: Kirigami.Units.largeSpacing
                            highlighted: true
                            label: i18n("Close all from %1", row.model.applicationName || "")
                            onClicked: center.history.close(row.idx)
                        }
                    }

                    Rectangle {
                        id: glass
                        visible: !row.header
                        width: parent.width
                        height: row.header ? 0 : content.implicitHeight + Kirigami.Units.largeSpacing * 2
                        radius: Theme.radiusCard
                        color: Qt.rgba(1, 1, 1, glassHover.hovered ? 0.12 : 0.07)
                        border.width: 1
                        border.color: Qt.rgba(1, 1, 1, 0.08)
                        Behavior on color { ColorAnimation { duration: Theme.durationHover } }
                        HoverHandler { id: glassHover }
                        Loader {
                            id: content
                            x: Kirigami.Units.largeSpacing; y: Kirigami.Units.largeSpacing
                            width: parent.width - 2 * x
                            active: !row.header
                            sourceComponent: NotificationCard {
                                n: row.model
                                manager: center.history
                                modelIndex: row.idx
                                history: true
                                showApp: !row.model.isInGroup
                                bodyLines: 3
                            }
                        }
                    }
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: list.count === 0
            spacing: Kirigami.Units.largeSpacing
            Item { Layout.fillWidth: true; Layout.fillHeight: true }
            Kirigami.Icon {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: Kirigami.Units.iconSizes.large
                Layout.preferredHeight: Layout.preferredWidth
                source: "notifications-symbolic"
                color: Qt.rgba(1, 1, 1, 0.5)
                isMask: true
            }
            PlasmaComponents.Label {
                Layout.alignment: Qt.AlignHCenter
                text: NotificationManager.Server.valid ? i18n("No notifications")
                                                       : i18n("Another program shows the notifications")
                color: Qt.rgba(1, 1, 1, 0.7)
            }
            Item { Layout.fillWidth: true; Layout.fillHeight: true }
        }
    }
}

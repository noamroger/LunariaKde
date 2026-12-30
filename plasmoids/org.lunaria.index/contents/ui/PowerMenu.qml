/*
 * The power menu of the Index launcher: a small glass card that opens above
 * the power button with Sleep, Log out and Shut down.
 */
import QtQuick
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami
import "lunaria"

T.Popup {
    id: menu

    // Sessions.SessionManagement from IndexView
    property var sessions

    property var tr: text => text

    // Emitted after an action ran, so the launcher can close
    signal actionTriggered()

    readonly property real gu: Kirigami.Units.gridUnit

    padding: Math.round(gu * 0.3)
    implicitWidth: Math.round(gu * 10)
    implicitHeight: list.implicitHeight + topPadding + bottomPadding
    focus: true
    closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutsideParent

    onOpened: {
        list.currentIndex = list.count - 1;
        list.forceActiveFocus();
    }

    function run(action) {
        close();
        actionTriggered();
        if (action === "suspend") {
            sessions.suspend();
        } else if (action === "logout") {
            sessions.requestLogout();
        } else if (action === "shutdown") {
            sessions.requestShutdown();
        }
    }

    background: Kirigami.ShadowedRectangle {
        radius: Math.round(menu.gu * 0.75)
        color: Qt.tint(Kirigami.Theme.backgroundColor, Qt.rgba(1, 1, 1, 0.07))
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.14)
        shadow.size: Math.round(menu.gu * 0.9)
        shadow.yOffset: Math.round(menu.gu * 0.15)
        shadow.color: Qt.rgba(0, 0, 0, 0.35)
    }

    enter: Transition {
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.durationHover; easing.type: Easing.OutCubic }
        NumberAnimation { property: "scale"; from: 0.92; to: 1; duration: Theme.durationHover; easing.type: Easing.OutCubic }
    }
    exit: Transition {
        NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Theme.durationHover; easing.type: Easing.OutCubic }
    }
    // grow out of the power button (bottom-right corner)
    transformOrigin: T.Popup.BottomRight

    contentItem: ListView {
        id: list
        implicitHeight: contentHeight
        interactive: false
        keyNavigationEnabled: true
        currentIndex: -1
        model: [
            { action: "suspend", text: menu.tr("Sleep"), icon: "system-suspend-symbolic",
              fallback: "system-suspend", available: !menu.sessions || menu.sessions.canSuspend },
            { action: "logout", text: menu.tr("Log out"), icon: "system-log-out-symbolic",
              fallback: "system-log-out", available: !menu.sessions || menu.sessions.canLogout },
            { action: "shutdown", text: menu.tr("Shut down"), icon: "system-shutdown-symbolic",
              fallback: "system-shutdown", available: !menu.sessions || menu.sessions.canShutdown }
        ].filter(entry => entry.available)
        delegate: ResultRow {
            required property int index
            required property var modelData
            width: ListView.view.width
            icon: modelData.icon
            fallbackIcon: modelData.fallback
            title: modelData.text
            current: ListView.isCurrentItem
            pressed: mouse.pressed
            MouseArea {
                id: mouse
                parent: body
                anchors.fill: parent
                hoverEnabled: true
                onEntered: list.currentIndex = index
                onClicked: menu.run(modelData.action)
            }
        }
        Keys.onReturnPressed: if (currentIndex >= 0) menu.run(model[currentIndex].action)
        Keys.onEnterPressed: event => Keys.returnPressed(event)
    }
}

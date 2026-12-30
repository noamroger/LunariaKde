/*
 * Lunaria logout screen: the desktop stays visible behind a dark blurred veil,
 * with the user, a row of large round glass buttons and, when one action was
 * asked for, a ring that empties around its button until it runs.
 *
 * Plasma's logout program (ksmserver-logout-greeter) provides sdtype, maysd,
 * canLogout, spdMethods, screenGeometry and the messages about updates and boot
 * options, and connects to the signals below. If this file fails, it shows its
 * own screen.
 *
 * The files of this folder are the same in both global themes (the CI checks it).
 */
import QtQuick
import org.kde.coreaddons as KCoreAddons
import org.kde.plasma.private.sessions
import "lunaria"
import "timer.js" as Countdown

Item {
    id: root
    // Plasma 6.8 no longer gives the geometry: the window is the screen
    width: typeof screenGeometry !== "undefined" ? screenGeometry.width : Screen.width
    height: typeof screenGeometry !== "undefined" ? screenGeometry.height : Screen.height

    signal logoutRequested()
    signal haltRequested()
    signal haltUpdateRequested()
    signal suspendRequested(int spdMethod)
    signal rebootRequested()
    signal rebootRequested2(int opt)
    signal rebootUpdateRequested()
    signal cancelRequested()
    signal lockScreenRequested()
    signal cancelSoftwareUpdateRequested()

    // KDE's translations moved to the shell in Plasma 6.8
    readonly property string domain: {
        const old = "plasma_lookandfeel_org.kde.lookandfeel";
        return i18nd(old, "&Cancel") !== "&Cancel" ? old : "plasma_shell_org.kde.plasma.desktop";
    }
    readonly property string fontFamily: "DM Sans"
    // 1 at 1080p
    readonly property real unit: Math.max(0.6, Math.min(width / 1920, height / 1080))
    readonly property bool showAll: sdtype === ShutdownType.ShutdownTypeDefault
    // older versions of Plasma lack some of these
    readonly property bool updates: typeof softwareUpdatePending !== "undefined" && !!softwareUpdatePending

    property int timeout: 30
    property int remaining: timeout
    property bool leaving: false

    KCoreAddons.KUser { id: user }
    SessionsModel {
        id: otherSessions
        includeUnusedSessions: false    // your own session is left out by default
    }

    // The disc closes over the desktop, then the action runs. The timer runs
    // it even if the animation cannot.
    property var pending: null
    function leave(action) {
        if (!leaving) {
            leaving = true;
            countdown.stop();
            pending = action;
            iris.start();
            act.start();
        }
    }
    Timer { id: act; interval: iris.duration + 40; onTriggered: root.pending() }
    // Plasma 6.0 and 6.1 install updates on the plain request and do not know
    // the other one; newer versions have closed this screen by then.
    function withUpdates(request, plain) {
        request();
        fallback.plain = plain;
        fallback.start();
    }
    Timer { id: fallback; property var plain; interval: 3000; onTriggered: plain() }
    function rebootWithUpdates() { withUpdates(rebootUpdateRequested, rebootRequested); }
    function haltWithUpdates() { withUpdates(haltUpdateRequested, haltRequested); }

    readonly property var actions: {
        const reboot = sdtype === ShutdownType.ShutdownTypeReboot;
        const halt = sdtype === ShutdownType.ShutdownTypeHalt;
        const logout = sdtype === ShutdownType.ShutdownTypeNone;
        const restartGlyph = "M19 12 A7 7 0 1 1 16.5 6.6 M17 3 V7 H13";
        const powerGlyph = "M12 3 V11 M7.5 6.5 A7.5 7.5 0 1 0 16.5 6.5";
        const updateGlyph = "M12 4 V14 M8 10.5 L12 14.5 L16 10.5 M5 19 H19";
        return [
            { on: showAll && spdMethods.SuspendState, text: i18ndc(domain, "Suspend to RAM", "Slee&p"),
              glyph: "M19.5 14.5 A8 8 0 1 1 10 4.5 A6.3 6.3 0 0 0 19.5 14.5 Z",
              run: () => root.suspendRequested(2), stays: true },
            { on: showAll && spdMethods.HibernateState, text: i18nd(domain, "&Hibernate"),
              glyph: "M12 3 V21 M4.2 7.5 L19.8 16.5 M19.8 7.5 L4.2 16.5",
              run: () => root.suspendRequested(4), stays: true },
            { on: maysd && updates && (reboot || showAll), text: i18ndc(domain, "@action:button Keep short", "Install Updates and Restart"),
              glyph: updateGlyph, run: () => root.rebootWithUpdates(), first: reboot },
            { on: maysd && (reboot || showAll), text: showAll ? i18nd(domain, "&Restart") : i18nd(domain, "&Restart Now"),
              glyph: restartGlyph, run: () => root.rebootRequested(), first: reboot && !updates },
            { on: maysd && updates && (halt || showAll), text: i18ndc(domain, "@action:button Keep short", "Install Updates and Shut Down"),
              glyph: updateGlyph, run: () => root.haltWithUpdates(), first: halt || showAll },
            { on: maysd && (halt || showAll), text: showAll ? i18nd(domain, "&Shut Down") : i18nd(domain, "&Shut Down Now"),
              glyph: powerGlyph, run: () => root.haltRequested(), first: (halt || showAll) && !updates },
            { on: canLogout && (logout || showAll), text: showAll ? i18nd(domain, "&Log Out") : i18nd(domain, "&Log Out Now"),
              glyph: "M14 4 H7 A2 2 0 0 0 5 6 V18 A2 2 0 0 0 7 20 H14 M10 12 H20 M16.5 8.5 L20 12 L16.5 15.5",
              run: () => root.logoutRequested(), first: logout || !maysd }
        ].filter(a => a.on);
    }
    // the action the countdown runs, also when its button is not offered
    readonly property var countdownAction: {
        switch (sdtype) {
        case ShutdownType.ShutdownTypeReboot:
            return () => updates ? root.rebootWithUpdates() : root.rebootRequested();
        case ShutdownType.ShutdownTypeHalt:
            return () => updates ? root.haltWithUpdates() : root.haltRequested();
        default:
            return () => root.logoutRequested();
        }
    }

    Timer {
        id: countdown
        interval: 1000
        repeat: true
        running: !root.showAll
        onTriggered: {
            root.remaining--;
            if (root.remaining <= 0) {
                root.leave(root.countdownAction);
            }
        }
        Component.onCompleted: Countdown.onStop(() => countdown.stop())
    }

    readonly property string message: {
        const n = remaining;
        if (!countdown.running && !leaving) {
            return "";
        }
        switch (sdtype) {
        case ShutdownType.ShutdownTypeReboot:
            return updates ? i18ndp(domain, "Installing software updates and restarting in 1 second", "Installing software updates and restarting in %1 seconds", n)
                           : i18ndp(domain, "Restarting in 1 second", "Restarting in %1 seconds", n);
        case ShutdownType.ShutdownTypeNone:
            return i18ndp(domain, "Logging out in 1 second", "Logging out in %1 seconds", n);
        case ShutdownType.ShutdownTypeHalt:
            return updates ? i18ndp(domain, "Installing software updates and shutting down in 1 second", "Installing software updates and shutting down in %1 seconds", n)
                           : i18ndp(domain, "Shutting down in 1 second", "Shutting down in %1 seconds", n);
        }
        return "";
    }
    readonly property var notes: {
        const list = [];
        const off = sdtype !== ShutdownType.ShutdownTypeNone;
        if (off && otherSessions.count > 0) {
            list.push(i18ndp(domain,
                "One other user is currently logged in. If the computer is shut down or restarted, that user may lose work.",
                "%1 other users are currently logged in. If the computer is shut down or restarted, those users may lose work.",
                otherSessions.count));
        }
        if (!maysd || !(showAll || sdtype === ShutdownType.ShutdownTypeReboot)) {
            return list; // the rest is about restarting
        }
        if (typeof rebootToFirmwareSetup !== "undefined" && rebootToFirmwareSetup) {
            list.push(i18nd(domain, "When restarted, the computer will enter the firmware setup screen."));
        }
        if (typeof rebootToBootLoaderMenu !== "undefined" && rebootToBootLoaderMenu) {
            list.push(i18nd(domain, "When restarted, the computer will enter the boot loader menu."));
        }
        if (typeof rebootToBootLoaderEntry !== "undefined" && rebootToBootLoaderEntry) {
            list.push(i18ndc(domain, "%1 is a boot loader entry", "When restarted, the computer will switch to %1.", rebootToBootLoaderEntry));
        }
        return list;
    }

    // the logout program blurs what is behind the window
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.rgba(0.03, 0.08, 0.16, 0.76) }
            GradientStop { position: 1; color: Qt.rgba(0.01, 0.03, 0.08, 0.90) }
        }
    }
    MouseArea {
        anchors.fill: parent
        onClicked: root.cancelRequested()
    }

    Column {
        id: content
        anchors.centerIn: parent
        width: Math.min(root.width * 0.9, 1500 * root.unit)
        spacing: Math.round(30 * root.unit)

        UserBadge {
            anchors.horizontalCenter: parent.horizontalCenter
            unit: root.unit
            fontFamily: root.fontFamily
            name: user.fullName || user.loginName
            picture: user.faceIconUrl
        }
        // keeps its height when the countdown stops, so nothing jumps
        Text {
            width: parent.width
            visible: !root.showAll
            text: root.message || " "
            color: Theme.glassText
            opacity: root.message ? 0.9 : 0
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            font.family: root.fontFamily
            font.pixelSize: Math.round(22 * root.unit)
            Behavior on opacity { NumberAnimation { duration: Theme.durationResize } }
        }
        Item { width: 1; height: Math.round(6 * root.unit) }

        Flow {
            id: row
            anchors.horizontalCenter: parent.horizontalCenter
            readonly property real cell: Math.round(200 * root.unit)
            readonly property int perLine: Math.max(1, Math.min(root.actions.length, Math.floor((parent.width + spacing) / (cell + spacing))))
            width: perLine * cell + (perLine - 1) * spacing
            spacing: Math.round(8 * root.unit)

            Repeater {
                id: buttons
                model: root.actions
                delegate: Item {
                    id: slot
                    required property int index
                    required property var modelData
                    property alias button: action
                    width: row.cell
                    height: action.height

                    SessionButton {
                        id: action
                        anchors.horizontalCenter: parent.horizontalCenter
                        size: Math.round(112 * root.unit)
                        fontSize: Math.round(20 * root.unit)
                        fontFamily: root.fontFamily
                        showLabel: true
                        label: slot.modelData.text
                        glyph: slot.modelData.glyph
                        primary: !!slot.modelData.first
                        progress: countdown.running && slot.modelData.first ? (root.remaining - 1) / root.timeout : -1
                        focus: !!slot.modelData.first
                        onClicked: {
                            if (slot.modelData.stays) {
                                slot.modelData.run();
                            } else {
                                root.leave(slot.modelData.run);
                            }
                        }
                        Component.onCompleted: if (slot.modelData.first) { forceActiveFocus(); }
                        Keys.onLeftPressed: root.move(slot.index - 1)
                        Keys.onRightPressed: root.move(slot.index + 1)
                        Keys.onUpPressed: root.move(slot.index)
                        Keys.onDownPressed: cancel.forceActiveFocus()
                    }
                    // the buttons rise one after the other
                    opacity: 0
                    transform: Translate { id: rise; y: Math.round(28 * root.unit) }
                    SequentialAnimation {
                        running: true
                        PauseAnimation { duration: Theme.still ? 0 : 60 + 45 * slot.index }
                        ParallelAnimation {
                            NumberAnimation { target: slot; property: "opacity"; to: 1; duration: Theme.durationReveal; easing.type: Easing.OutCubic }
                            NumberAnimation { target: rise; property: "y"; to: 0; duration: Theme.durationReveal; easing.type: Easing.OutCubic }
                        }
                    }
                }
            }
        }

        Repeater {
            model: root.notes
            delegate: Text {
                required property string modelData
                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.min(parent.width, 760 * root.unit)
                text: modelData
                textFormat: Text.PlainText
                color: Theme.glassText
                opacity: 0.75
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                font.family: root.fontFamily
                font.pixelSize: Math.round(18 * root.unit)
            }
        }
        Item { width: 1; height: Math.round(10 * root.unit) }

        // Cancel, a pill like the buttons of the LunariaOS windows
        Item {
            id: cancel
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.round(cancelText.implicitWidth + 68 * root.unit)
            height: Math.round(52 * root.unit)
            activeFocusOnTab: true
            readonly property bool lit: cancelMouse.containsMouse || activeFocus
            Accessible.role: Accessible.Button
            Accessible.name: cancelText.text
            Accessible.onPressAction: root.cancelRequested()
            Keys.onReturnPressed: root.cancelRequested()
            Keys.onEnterPressed: root.cancelRequested()
            Keys.onSpacePressed: root.cancelRequested()
            Keys.onUpPressed: root.move(-1)
            Frost {
                anchors.fill: parent
                tint: cancel.lit ? "#FFFFFF" : Theme.glass
                tintStrength: cancel.lit ? 0.24 : 0.48
                rimStrength: cancel.activeFocus ? 0.85 : 0.26
            }
            Text {
                id: cancelText
                anchors.centerIn: parent
                text: i18nd(root.domain, "&Cancel").replace(/\s*\(&.\)|&/g, "")
                color: Theme.glassText
                font.family: root.fontFamily
                font.pixelSize: Math.round(20 * root.unit)
                font.weight: Font.Medium
            }
            MouseArea {
                id: cancelMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.cancelRequested()
            }
        }
    }

    // -1: the main action, or the first one
    function move(i) {
        const n = buttons.count;
        if (i < 0 && cancel.activeFocus) {
            i = Math.max(0, actions.findIndex(a => a.first));
        }
        if (n > 0) {
            buttons.itemAt((i + n) % n).button.forceActiveFocus();
        }
    }

    Iris { id: iris; anchors.fill: parent }

    opacity: 0
    NumberAnimation on opacity { from: 0; to: 1; duration: Theme.durationResize; easing.type: Easing.OutCubic }

    // any key other than the ones that answer stops the countdown
    Shortcut { sequence: "Escape"; onActivated: root.cancelRequested() }
    Keys.onPressed: event => {
        Countdown.stop();
        event.accepted = false;
    }
}

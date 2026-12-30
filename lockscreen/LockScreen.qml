/*
 * Lunaria lock screen, as on LunariaOS: a huge clock at the top of the
 * wallpaper, network and battery in the corner, the music that is playing in a
 * glass card tinted with the album colours, and, when you touch the mouse or
 * keyboard, the user (picture and name side by side) above a wide frosted
 * password field, with the power menu in the bottom right corner. A dark disc
 * grows over the screen when it unlocks.
 *
 * Plasma 6 reads the lock screen from the shell package, so lunaria-shell.sh
 * places this file over the stock one at each login. The screen locker draws
 * the wallpaper behind this item. set-clock-style.sh edits the clockStyle line.
 * Everything that depends on a Plasma library is in a Loader, so that only that
 * part is missing if the library changes; if this file fails, the screen locker
 * shows its own.
 */
import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import "lunaria"

Item {
    id: root

    // magic properties and signals the screen locker looks for
    property bool debug: false
    property string notification
    signal clearPassword()
    signal notificationRepeated()
    property bool viewVisible: false
    property bool suspendToRamSupported: false
    property bool suspendToDiskSupported: false
    signal suspendToDisk()
    signal suspendToRam()

    property string clockStyle: "bold"
    readonly property string fontFamily: "DM Sans"
    readonly property color accent: Theme.accent
    // 1 at 1080p
    readonly property real unit: Math.max(0.6, Math.min(width / 1920, height / 1080))
    property string message: ""
    property bool waiting: false
    property bool noPassword: false
    property bool active: false
    // wallpaper: the item the screen locker draws behind this one
    readonly property Item picture: typeof wallpaper !== "undefined" ? wallpaper : null
    readonly property var session: sessionLoader.item
    readonly property string shellDomain: "plasma_shell_org.kde.plasma.desktop"

    implicitWidth: 1280
    implicitHeight: 800

    onClearPassword: { password.text = ""; password.hidePassword(); }

    WallpaperGuard { picture: root.picture }

    // user switching, and the notice before the computer sleeps
    Loader { id: sessionLoader; source: "SessionActions.qml" }
    Connections {
        target: root.session
        ignoreUnknownSignals: true
        function onAboutToSuspend() { root.clearPassword(); }
    }
    // Caps Lock and keyboard layouts
    Loader { id: keyboardLoader; source: "KeyboardState.qml" }
    readonly property bool capsLock: !!keyboardLoader.item && keyboardLoader.item.capsLock

    // The disc covers the screen, then the locker quits. The timer unlocks
    // even if the animation cannot run.
    function leave() {
        iris.start();
        quitTimer.start();
    }
    Timer { id: quitTimer; interval: iris.duration + 40; onTriggered: Qt.quit() }

    Connections {
        target: authenticator
        function onFailed(kind) {
            if (kind != 0) {
                return; // a fingerprint or smartcard attempt, not the password
            }
            watchdog.stop();
            root.waiting = false;
            root.message = i18ndc(root.shellDomain, "@info:status", "Unlocking failed");
            password.reject();
            retry.restart();
        }
        function onSucceeded() {
            if (root.renews) {
                authenticator.stopAuthenticating();
            }
            if (authenticator.hadPrompt !== false) {
                root.leave();
            } else {
                root.noPassword = true;
                root.active = true;
            }
        }
        function onInfoMessageChanged() { root.message = authenticator.infoMessage; }
        function onErrorMessageChanged() { root.message = authenticator.errorMessage; }
        function onPromptForSecretChanged() { password.forceActiveFocus(); }
    }

    // The screen locker refuses a new attempt for 3 seconds. A password typed
    // in the meantime waits for its turn.
    property bool queued: false
    Timer {
        id: retry
        interval: 3000
        onTriggered: {
            authenticator.startAuthenticating();
            if (root.queued) {
                answer.start();
            }
        }
    }
    Timer {
        id: answer
        interval: 250
        repeat: true
        onTriggered: {
            if (!authenticator.inPasswordDelay) {
                stop();
                root.queued = false;
                authenticator.respond(password.text);
            }
        }
    }
    // If the locker never answers, the field opens again: nobody stays locked
    // out by a lost password.
    Timer {
        id: watchdog
        interval: 20000
        onTriggered: {
            answer.stop();
            root.queued = false;
            root.waiting = false;
            authenticator.startAuthenticating();
            password.forceActiveFocus();
        }
    }
    // Plasma 6.8 stops listening unless it is asked again every second
    readonly property bool renews: authenticator.inPasswordDelay !== undefined
    Timer {
        interval: 1000
        repeat: true
        running: root.renews && root.active && !retry.running && !authenticator.unlocked
        onTriggered: authenticator.startAuthenticating()
    }
    onActiveChanged: {
        if (!active && renews) {
            authenticator.stopAuthenticating();
        }
    }
    Timer {
        interval: 5000
        running: root.message.length > 0 && !root.waiting
        onTriggered: root.message = ""
    }
    // back to the clock alone after a while without input
    Timer {
        id: idle
        interval: 12000
        running: root.active && password.text.length === 0 && !root.noPassword && !power.open && !keyboard.open
        onTriggered: root.active = false
    }

    function wake() {
        if (!root.active) {
            root.active = true;
            if (!retry.running) {
                authenticator.startAuthenticating();
            }
        }
        idle.restart();
        password.forceActiveFocus();
    }

    function unlock() {
        if (root.noPassword) {
            root.leave();
            return;
        }
        if (password.text.length === 0 || root.waiting) {
            return;
        }
        root.waiting = true;
        root.message = "";
        watchdog.restart();
        if (retry.running || authenticator.inPasswordDelay) {
            root.queued = true;
            if (!retry.running) {
                answer.start();
            }
        } else {
            authenticator.respond(password.text);
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: root.active ? Qt.ArrowCursor : Qt.BlankCursor
        property point last: Qt.point(-1, -1)
        onPositionChanged: mouse => {
            // the first event is only the cursor appearing
            if (last.x >= 0 && (Math.abs(mouse.x - last.x) + Math.abs(mouse.y - last.y)) > 4) {
                root.wake();
            }
            last = Qt.point(mouse.x, mouse.y);
        }
        onPressed: { power.close(); keyboard.close(); root.wake(); }
    }

    // soft shade so the text reads on any wallpaper
    Rectangle {
        anchors.fill: parent
        opacity: root.active ? 1 : 0.6
        Behavior on opacity { NumberAnimation { duration: Theme.durationReveal } }
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.25) }
            GradientStop { position: 0.45; color: Qt.rgba(0, 0, 0, 0.05) }
            GradientStop { position: 0.7; color: Qt.rgba(0, 0, 0, 0.05) }
            GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.35) }
        }
    }

    Clock {
        id: clock
        readonly property bool big: root.clockStyle === "bold"
        anchors.horizontalCenter: parent.horizontalCenter
        // the bold clock stays at the top; the others move up on input
        y: big ? Math.round(root.height * 0.01)
           : root.active || musicLoader.shown ? Math.round(root.height * 0.08)
           : Math.round((root.height - height) * 0.4)
        style: root.clockStyle
        fontFamily: root.fontFamily
        size: big ? Math.round(118 * root.unit) : Math.round(Math.min(root.height * 0.14, 136))
        scale: root.active && !big ? 0.9 : 1
        Behavior on y { NumberAnimation { duration: Theme.durationReveal; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: Theme.durationReveal; easing.type: Easing.OutCubic } }
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: Qt.rgba(0, 0, 0, 0.3)
            shadowBlur: 0.6
            shadowVerticalOffset: 2
        }
    }

    // music card (Plasma's MPRIS library; no card without it)
    Loader {
        id: musicLoader
        readonly property bool shown: status === Loader.Ready && item.hasPlayer
        anchors.horizontalCenter: parent.horizontalCenter
        y: clock.y + clock.height * clock.scale + Math.round(24 * root.unit)
        source: "MusicCard.qml"
        onLoaded: {
            item.fontFamily = Qt.binding(() => root.fontFamily);
            item.unit = Qt.binding(() => root.unit);
        }
        opacity: shown ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durationReveal } }
    }

    ColumnLayout {
        id: login
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Math.round(root.height * 0.05) - (root.active ? 0 : 30) + (touchKeyboard.item && touchKeyboard.item.visible ? touchKeyboard.height : 0)
        spacing: Math.round(22 * root.unit)
        // stays "visible" while hidden so the password field gets the keys
        opacity: root.active ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durationReveal } }
        Behavior on anchors.bottomMargin { NumberAnimation { duration: Theme.durationReveal; easing.type: Easing.OutCubic } }

        UserBadge {
            Layout.alignment: Qt.AlignHCenter
            unit: root.unit
            fontFamily: root.fontFamily
            name: kscreenlocker_userName
            picture: kscreenlocker_userImage
                ? "file://" + kscreenlocker_userImage.split("/").map(encodeURIComponent).join("/") : ""
        }

        Item {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: Math.round(Math.min(root.width * 0.86, 720 * root.unit))
            Layout.preferredHeight: Math.round(64 * root.unit)

            PasswordField {
                id: password
                anchors.fill: parent
                visible: !root.noPassword
                unit: root.unit
                fontFamily: root.fontFamily
                picture: root.picture
                track: [root.width, root.height, login.y]
                placeholder: i18nd(root.shellDomain, "Password")
                busy: root.waiting
                focus: true
                onTyped: root.wake()
                onAccepted: root.unlock()
                onTouched: {
                    if (touchKeyboard.item) {
                        touchKeyboard.item.wanted = true;
                        Qt.inputMethod.show();
                    }
                }
                onEscaped: {
                    root.clearPassword();
                    root.active = false;
                }
            }

            // no password needed: a single unlock button
            SessionButton {
                anchors.centerIn: parent
                visible: root.noPassword
                onVisibleChanged: if (visible) forceActiveFocus()
                size: Math.round(60 * root.unit)
                primary: true
                glyph: "M9 6 L15 12 L9 18"
                label: i18ndc(root.shellDomain, "@action:button no-password unlock", "Unlock")
                onClicked: root.unlock()
            }
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredHeight: Math.round(20 * root.unit)
            text: root.message || (root.capsLock ? i18ndc(root.shellDomain, "@info:status", "Caps Lock is on") : root.hint)
            textFormat: Text.PlainText
            color: "#FFFFFF"
            opacity: text.length > 0 ? 0.9 : 0
            font.family: root.fontFamily
            font.pixelSize: Math.round(16 * root.unit)
            Behavior on opacity { NumberAnimation { duration: Theme.durationResize } }
        }
    }

    // other ways to unlock: fingerprint, smartcard
    Loader { id: hintLoader; source: "UnlockHint.qml" }
    readonly property string hint: hintLoader.item ? hintLoader.item.text : ""

    // Only a bonus: in a Loader, so that the password never depends on it
    Loader {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Math.round(34 * root.unit)
        asynchronous: true
        source: "lunaria/StatusRow.qml"
        onLoaded: {
            item.unit = Qt.binding(() => root.unit);
            item.fontFamily = Qt.binding(() => root.fontFamily);
        }
    }

    CornerMenu {
        id: keyboard
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: Math.round(34 * root.unit)
        opacity: login.opacity
        enabled: root.active
        unit: root.unit
        fontFamily: root.fontFamily
        picture: root.picture
        label: i18ndc(root.shellDomain, "Button to change keyboard layout", "Switch layout")
        glyph: "M3 7 H21 V17 H3 Z M7 10.5 H7.01 M10.4 10.5 H10.41 M13.7 10.5 H13.71 M17 10.5 H17.01 M8 14 H16"
        entries: keyboardLoader.item ? keyboardLoader.item.entries : []
        onClosed: password.forceActiveFocus()
    }
    CornerMenu {
        id: power
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: Math.round(34 * root.unit)
        opacity: login.opacity
        enabled: root.active
        alignRight: true
        unit: root.unit
        fontFamily: root.fontFamily
        picture: root.picture
        label: i18nd("plasma_lookandfeel_org.kde.lookandfeel", "Shut Down")
        glyph: "M12 3 V11 M7.5 6.5 A7.5 7.5 0 1 0 16.5 6.5"
        // the locker's own signals up to Plasma 6.6, the session library since 6.7
        entries: [
            { on: root.suspendToRamSupported || (!!root.session && root.session.canSuspend), text: i18ndc(root.shellDomain, "@action:button", "Slee&p"),
              glyph: "M19.5 14.5 A8 8 0 1 1 10 4.5 A6.3 6.3 0 0 0 19.5 14.5 Z", run: () => root.suspendToRamSupported ? root.suspendToRam() : root.session.suspend() },
            { on: root.suspendToDiskSupported || (!!root.session && root.session.canHibernate), text: i18ndc(root.shellDomain, "@action:button", "&Hibernate"),
              glyph: "M12 3 V21 M4.2 7.5 L19.8 16.5 M19.8 7.5 L4.2 16.5", run: () => root.suspendToDiskSupported ? root.suspendToDisk() : root.session.hibernate() },
            { on: !!root.session && root.session.canSwitchUser, text: i18ndc(root.shellDomain, "@action:button", "Switch &User"),
              glyph: "M9 11 A3.5 3.5 0 1 0 8.99 11 M2.5 19.5 C2.5 13.5 15.5 13.5 15.5 19.5 M16 4.5 A3.5 3.5 0 0 1 16 11 M18.5 14.5 Q21.5 16 21.5 19.5",
              run: () => root.session.switchUser() }
        ].filter(e => e.on)
        onClosed: password.forceActiveFocus()
    }

    // volume and brightness keys: the screen locker looks for this item
    Loader {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: Math.round(40 * root.unit)
        active: root.viewVisible
        source: "LockOsd.qml"
    }

    Loader {
        id: touchKeyboard
        width: parent.width
        anchors.bottom: parent.bottom
        active: Qt.platform.pluginName === "xcb"
        source: "VirtualKeyboard.qml"
    }

    Iris { id: iris; anchors.fill: parent }

    // the screen appears softly
    opacity: 0
    NumberAnimation on opacity { from: 0; to: 1; duration: Theme.durationReveal; easing.type: Easing.OutCubic }

    Component.onCompleted: password.forceActiveFocus()
}

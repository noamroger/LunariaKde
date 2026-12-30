/*
 * Lunaria login screen for SDDM (Qt 6, SDDM 0.21+), matching the Lunaria
 * lock screen: a huge clock at the top of the wallpaper, battery in the
 * corner, the user (picture and name side by side) above a wide frosted
 * password field, the user, session and keyboard menu on the left and the
 * power menu on the right.
 */
import QtQml
import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import "lunaria"

Rectangle {
    id: root

    readonly property string fontFamily: config.font || "DM Sans"
    readonly property color accent: config.accent || Theme.accent
    // 1 at 1080p
    readonly property real unit: Math.max(0.6, Math.min(width / 1920, height / 1080))
    property string message: ""
    property bool waiting: false
    property int userIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0

    width: 1920
    height: 1080

    // SDDM's own words, in the language of the computer; without its library,
    // the English ones below are used
    Loader { id: textLoader; source: "Texts.qml" }
    readonly property var texts: textLoader.item || ({})

    Instantiator {
        model: (config.fontFiles || "").split(";").filter(f => f.length > 0)
        delegate: FontLoader {
            required property string modelData
            source: Qt.resolvedUrl(modelData)
        }
    }
    color: "#1B3A7A"

    // user name, real name and picture of the selected user
    property string userName: ""
    property string realName: ""
    property string userIcon: ""
    // the lists as the menu shows them, kept up to date by the delegates
    property var users: []
    property var sessions: []
    Repeater {
        model: userModel
        delegate: Item {
            required property int index
            required property string name
            required property string realName
            required property string icon
            Component.onCompleted: {
                root.users[index] = realName || name;
                root.usersChanged();
                update();
            }
            function update() {
                if (index === root.userIndex) {
                    root.userName = name;
                    root.realName = realName;
                    root.userIcon = icon;
                }
            }
            Connections {
                target: root
                function onUserIndexChanged() { update(); }
            }
        }
    }
    Repeater {
        model: sessionModel
        delegate: Item {
            required property int index
            required property string name
            Component.onCompleted: {
                root.sessions[index] = name;
                root.sessionsChanged();
            }
        }
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.waiting = false;
            root.message = root.texts.loginFailed || "Login failed";
            password.reject();
            password.forceActiveFocus();
        }
        function onInformationMessage(message) { root.message = message; }
        function onLoginSucceeded() {
            watchdog.stop();
            root.message = "";
            iris.start();
        }
    }

    Timer {
        interval: 5000
        running: root.message.length > 0
        onTriggered: root.message = ""
    }

    // If SDDM never answers, the field opens again
    Timer { id: watchdog; interval: 20000; onTriggered: { root.waiting = false; password.forceActiveFocus(); } }

    function login() {
        if (root.waiting) {
            return;
        }
        root.waiting = true;
        watchdog.restart();
        root.message = "";
        sddm.login(root.userName, password.text, root.sessionIndex);
    }

    Image {
        id: wallpaper
        anchors.fill: parent
        source: config.background || "background.png"
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }

    MouseArea {
        anchors.fill: parent
        onPressed: {
            options.close();
            power.close();
            password.forceActiveFocus();
        }
    }

    // soft shade so the text reads on any wallpaper
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.25) }
            GradientStop { position: 0.45; color: Qt.rgba(0, 0, 0, 0.05) }
            GradientStop { position: 0.7; color: Qt.rgba(0, 0, 0, 0.05) }
            GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.35) }
        }
    }

    Clock {
        readonly property bool big: style === "bold"
        anchors.horizontalCenter: parent.horizontalCenter
        y: big ? Math.round(root.height * 0.01) : Math.round(root.height * 0.08)
        style: config.clockStyle || "bold"
        fontFamily: root.fontFamily
        size: big ? Math.round(118 * root.unit) : Math.round(Math.min(root.height * 0.14, 136) * 0.9)
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: Qt.rgba(0, 0, 0, 0.3)
            shadowBlur: 0.6
            shadowVerticalOffset: 2
        }
    }

    ColumnLayout {
        id: login
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Math.round(root.height * 0.05)
        spacing: Math.round(22 * root.unit)

        UserBadge {
            Layout.alignment: Qt.AlignHCenter
            unit: root.unit
            fontFamily: root.fontFamily
            name: root.realName || root.userName
            // SDDM's stand-in picture is replaced by the initial
            picture: root.userIcon.endsWith("/faces/.face.icon") ? "" : root.userIcon
        }

        PasswordField {
            id: password
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: Math.round(Math.min(root.width * 0.86, 720 * root.unit))
            Layout.preferredHeight: Math.round(64 * root.unit)
            unit: root.unit
            fontFamily: root.fontFamily
            picture: wallpaper
            track: [root.width, root.height, login.y, wallpaper.status]
            placeholder: root.texts.password || "Password"
            busy: root.waiting
            focus: true
            onAccepted: root.login()
            Component.onCompleted: forceActiveFocus()
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredHeight: Math.round(20 * root.unit)
            text: root.message || (keyboard.capsLock ? root.texts.capslockWarning || "Caps Lock is on" : "")
            textFormat: Text.PlainText
            color: "#FFFFFF"
            opacity: text.length > 0 ? 0.9 : 0
            font.family: root.fontFamily
            font.pixelSize: Math.round(16 * root.unit)
            Behavior on opacity { NumberAnimation { duration: Theme.durationLeave } }
        }
    }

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

    // who logs in, to which desktop, with which keyboard
    readonly property string check: "M5 12.5 L10 17 L19 7"
    readonly property string userGlyph: "M12 11.5 A4 4 0 1 0 11.99 11.5 M4.5 20 C4.5 14 19.5 14 19.5 20"
    readonly property string screenGlyph: "M3.5 5 H20.5 V16 H3.5 Z M9 20 H15 M12 16 V20"
    readonly property string keyboardGlyph: "M3 7 H21 V17 H3 Z M7 10.5 H7.01 M10.4 10.5 H10.41 M13.7 10.5 H13.71 M17 10.5 H17.01 M8 14 H16"
    function choices(names, current, glyph, pick) {
        return names.length < 2 ? [] : names.map((name, i) => ({
            text: name, glyph: i === current ? check : glyph, checked: i === current, run: () => pick(i)
        }));
    }
    readonly property var layoutNames: {
        const names = [];
        const layouts = keyboard.layouts || [];
        for (let i = 0; i < layouts.length; i++) {
            names.push(layouts[i].longName);
        }
        return names;
    }

    CornerMenu {
        id: options
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: Math.round(34 * root.unit)
        unit: root.unit
        fontFamily: root.fontFamily
        picture: wallpaper
        label: root.texts.session || "Session"
        glyph: "M4 8 H11 M17 8 H20 M14 5.2 A2.8 2.8 0 1 0 14.01 5.2 M4 16 H7 M13 16 H20 M10 13.2 A2.8 2.8 0 1 0 10.01 13.2"
        entries: root.choices(root.users, root.userIndex, root.userGlyph, i => root.userIndex = i)
            .concat(root.choices(root.sessions, root.sessionIndex, root.screenGlyph, i => root.sessionIndex = i))
            .concat(root.choices(root.layoutNames, keyboard.currentLayout, root.keyboardGlyph, i => keyboard.currentLayout = i))
        onClosed: password.forceActiveFocus()
    }
    CornerMenu {
        id: power
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: Math.round(34 * root.unit)
        alignRight: true
        unit: root.unit
        fontFamily: root.fontFamily
        picture: wallpaper
        label: root.texts.shutdown || "Shut down"
        glyph: "M12 3 V11 M7.5 6.5 A7.5 7.5 0 1 0 16.5 6.5"
        entries: [
            { on: sddm.canSuspend, text: root.texts.suspend || "Sleep",
              glyph: "M19.5 14.5 A8 8 0 1 1 10 4.5 A6.3 6.3 0 0 0 19.5 14.5 Z", run: () => sddm.suspend() },
            { on: sddm.canReboot, text: root.texts.reboot || "Restart",
              glyph: "M19 12 A7 7 0 1 1 16.5 6.6 M17 3 V7 H13", run: () => sddm.reboot() },
            { on: sddm.canPowerOff, text: root.texts.shutdown || "Shut down",
              glyph: "M12 3 V11 M7.5 6.5 A7.5 7.5 0 1 0 16.5 6.5", run: () => sddm.powerOff() }
        ].filter(e => e.on)
        onClosed: password.forceActiveFocus()
    }

    Iris { id: iris; anchors.fill: parent }
}

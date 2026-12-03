/*
 * Lunaria lock screen, as on LunariaOS: a large clock on the wallpaper; when
 * you touch the mouse or keyboard, the clock moves up and the user with a
 * glass password pill fades in at the bottom.
 *
 * Plasma 6 reads the lock screen from the shell package, so lunaria-lockscreen.sh
 * places this file over the stock one at each login. The screen locker draws
 * the wallpaper behind this item. set-clock-style.sh edits the clockStyle line.
 */
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Effects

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

    property string clockStyle: "classic"
    readonly property string fontFamily: "DM Sans"
    readonly property color accent: "#2F7BF5"
    property string message: ""
    property bool waiting: false
    property bool noPassword: false
    property bool active: false

    implicitWidth: 1280
    implicitHeight: 800

    onClearPassword: password.text = ""

    Connections {
        target: authenticator
        function onFailed(kind) {
            if (kind != 0) {
                return; // a fingerprint or smartcard attempt, not the password
            }
            root.waiting = false;
            root.message = "Wrong password";
            password.text = "";
            shake.restart();
            retry.restart();
        }
        function onSucceeded() {
            if (authenticator.hadPrompt) {
                Qt.quit();
            } else {
                root.noPassword = true;
                root.active = true;
            }
        }
        function onInfoMessageChanged() { root.message = authenticator.infoMessage; }
        function onErrorMessageChanged() { root.message = authenticator.errorMessage; }
        function onPromptForSecretChanged() { password.forceActiveFocus(); }
    }

    // PAM needs a moment before it accepts a new attempt
    Timer {
        id: retry
        interval: 1500
        onTriggered: authenticator.startAuthenticating()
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
        running: root.active && password.text.length === 0 && !root.noPassword
        onTriggered: root.active = false
    }

    function wake() {
        if (!root.active) {
            root.active = true;
            authenticator.startAuthenticating();
        }
        idle.restart();
        password.forceActiveFocus();
    }

    function unlock() {
        if (root.noPassword) {
            Qt.quit();
            return;
        }
        if (password.text.length === 0 || root.waiting) {
            return;
        }
        root.waiting = true;
        root.message = "";
        authenticator.respond(password.text);
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        property point last: Qt.point(-1, -1)
        onPositionChanged: mouse => {
            // the first event is only the cursor appearing
            if (last.x >= 0 && (Math.abs(mouse.x - last.x) + Math.abs(mouse.y - last.y)) > 4) {
                root.wake();
            }
            last = Qt.point(mouse.x, mouse.y);
        }
        onPressed: root.wake()
    }

    // soft shade so the text reads on any wallpaper
    Rectangle {
        anchors.fill: parent
        opacity: root.active ? 1 : 0.6
        Behavior on opacity { NumberAnimation { duration: 400 } }
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.25) }
            GradientStop { position: 0.45; color: Qt.rgba(0, 0, 0, 0.05) }
            GradientStop { position: 0.7; color: Qt.rgba(0, 0, 0, 0.05) }
            GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.35) }
        }
    }

    Clock {
        id: clock
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.active ? Math.round(root.height * 0.08)
                       : Math.round((root.height - height) * 0.4)
        style: root.clockStyle
        fontFamily: root.fontFamily
        size: Math.round(Math.min(root.height * 0.14, 136))
        scale: root.active ? 0.9 : 1
        Behavior on y { NumberAnimation { duration: 450; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: 450; easing.type: Easing.OutCubic } }
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: Qt.rgba(0, 0, 0, 0.35)
            shadowBlur: 0.6
            shadowVerticalOffset: 2
        }
    }

    ColumnLayout {
        id: login
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Math.round(root.height * 0.08) - (root.active ? 0 : 30)
        spacing: 14
        // stays "visible" while hidden so the password field gets the keys
        opacity: root.active ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 350 } }
        Behavior on anchors.bottomMargin { NumberAnimation { duration: 450; easing.type: Easing.OutCubic } }

        // avatar: the user picture or the first letter of the name
        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 84
            Layout.preferredHeight: 84
            radius: width / 2
            color: root.accent
            border.width: 2
            border.color: Qt.rgba(1, 1, 1, 0.6)
            Text {
                anchors.centerIn: parent
                visible: face.status !== Image.Ready
                text: (kscreenlocker_userName || "?").charAt(0).toUpperCase()
                color: "#FFFFFF"
                font.family: root.fontFamily
                font.pixelSize: 36
                font.weight: Font.DemiBold
            }
            Image {
                id: face
                anchors.fill: parent
                anchors.margins: 2
                source: kscreenlocker_userImage ? "file://" + kscreenlocker_userImage : ""
                fillMode: Image.PreserveAspectCrop
                sourceSize: Qt.size(168, 168)
                visible: false
            }
            Rectangle {
                id: faceMask
                anchors.fill: face
                radius: width / 2
                visible: false
                layer.enabled: true
            }
            MultiEffect {
                anchors.fill: face
                source: face
                maskEnabled: true
                maskSource: faceMask
                visible: face.status === Image.Ready
            }
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: kscreenlocker_userName
            color: "#FFFFFF"
            font.family: root.fontFamily
            font.pixelSize: 22
            font.weight: Font.DemiBold
        }

        Item {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 300
            Layout.preferredHeight: 46

            QQC2.TextField {
                id: password
                width: parent.width
                height: parent.height
                visible: !root.noPassword
                echoMode: TextInput.Password
                passwordCharacter: "●"
                placeholderText: "Password"
                placeholderTextColor: Qt.rgba(1, 1, 1, 0.7)
                color: "#FFFFFF"
                selectionColor: root.accent
                font.family: root.fontFamily
                font.pixelSize: 16
                leftPadding: 20
                rightPadding: 48
                verticalAlignment: TextInput.AlignVCenter
                focus: true
                enabled: !root.waiting
                background: Rectangle {
                    radius: height / 2
                    color: Qt.rgba(1, 1, 1, password.activeFocus ? 0.24 : 0.18)
                    border.width: 1
                    border.color: Qt.rgba(1, 1, 1, password.activeFocus ? 0.55 : 0.3)
                }
                Keys.onReturnPressed: root.unlock()
                Keys.onEnterPressed: root.unlock()
                Keys.onEscapePressed: {
                    text = "";
                    root.active = false;
                }
                Keys.onPressed: event => {
                    root.wake();
                    event.accepted = false;
                }
            }

            RoundButton {
                anchors.right: parent.right
                anchors.rightMargin: root.noPassword ? (parent.width - width) / 2 : 6
                anchors.verticalCenter: parent.verticalCenter
                size: 34
                filled: true
                glyph: "M9 6 L15 12 L9 18"
                onClicked: root.unlock()
            }

            SequentialAnimation {
                id: shake
                NumberAnimation { target: password; property: "x"; to: -10; duration: 50 }
                NumberAnimation { target: password; property: "x"; to: 10; duration: 80 }
                NumberAnimation { target: password; property: "x"; to: -6; duration: 70 }
                NumberAnimation { target: password; property: "x"; to: 0; duration: 60 }
            }
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredHeight: 20
            text: root.message
            color: "#FFFFFF"
            opacity: text.length > 0 ? 0.9 : 0
            font.family: root.fontFamily
            font.pixelSize: 14
            Behavior on opacity { NumberAnimation { duration: 200 } }
        }
    }

    Component.onCompleted: password.forceActiveFocus()
}

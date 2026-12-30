/*
 * Lunaria lock screen, as on LunariaOS: a huge clock at the top of the
 * wallpaper, the music that is playing in a glass card tinted with the album
 * colours, and, when you touch the mouse or keyboard, the user (picture and
 * name side by side) above a wide glass password field with an eye button.
 *
 * Plasma 6 reads the lock screen from the shell package, so lunaria-shell.sh
 * places this file over the stock one at each login. The screen locker draws
 * the wallpaper behind this item. set-clock-style.sh edits the clockStyle line.
 */
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Effects
import QtQuick.Shapes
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
        Behavior on y { NumberAnimation { duration: 450; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: 450; easing.type: Easing.OutCubic } }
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
        Behavior on opacity { NumberAnimation { duration: 400 } }
    }

    ColumnLayout {
        id: login
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Math.round(root.height * 0.05) - (root.active ? 0 : 30)
        spacing: Math.round(22 * root.unit)
        // stays "visible" while hidden so the password field gets the keys
        opacity: root.active ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 350 } }
        Behavior on anchors.bottomMargin { NumberAnimation { duration: 450; easing.type: Easing.OutCubic } }

        // user: round picture (or initial) and name, side by side
        Row {
            Layout.alignment: Qt.AlignHCenter
            spacing: Math.round(16 * root.unit)

            Rectangle {
                id: avatar
                anchors.verticalCenter: parent.verticalCenter
                width: Math.round(64 * root.unit)
                height: width
                radius: width / 2
                color: root.accent
                border.width: Math.max(2, Math.round(3 * root.unit))
                border.color: "#FFFFFF"
                Text {
                    anchors.centerIn: parent
                    visible: face.status !== Image.Ready
                    text: (kscreenlocker_userName || "?").charAt(0).toUpperCase()
                    color: "#FFFFFF"
                    font.family: root.fontFamily
                    font.pixelSize: Math.round(avatar.width * 0.45)
                    font.weight: Font.DemiBold
                }
                Image {
                    id: face
                    anchors.fill: parent
                    anchors.margins: avatar.border.width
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
                anchors.verticalCenter: parent.verticalCenter
                text: kscreenlocker_userName
                color: "#FFFFFF"
                font.family: root.fontFamily
                font.pixelSize: Math.round(44 * root.unit)
                font.weight: Font.Medium
            }
        }

        Item {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: Math.round(Math.min(root.width * 0.86, 720 * root.unit))
            Layout.preferredHeight: Math.round(64 * root.unit)

            QQC2.TextField {
                id: password
                width: parent.width
                height: parent.height
                visible: !root.noPassword
                echoMode: reveal.on ? TextInput.Normal : TextInput.Password
                passwordCharacter: "●"
                placeholderText: ""
                color: "#FFFFFF"
                selectionColor: root.accent
                font.family: root.fontFamily
                font.pixelSize: Math.round(22 * root.unit)
                leftPadding: Math.round(30 * root.unit)
                rightPadding: Math.round(72 * root.unit)
                verticalAlignment: TextInput.AlignVCenter
                focus: true
                enabled: !root.waiting
                background: Rectangle {
                    radius: height / 2
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: Qt.rgba(1, 1, 1, password.activeFocus ? 0.20 : 0.16) }
                        GradientStop { position: 1; color: Qt.rgba(1, 1, 1, password.activeFocus ? 0.14 : 0.10) }
                    }
                    border.width: Math.max(1, Math.round(2 * root.unit))
                    border.color: Qt.rgba(1, 1, 1, password.activeFocus ? 0.45 : 0.28)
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

            // eye: show or hide the password
            Item {
                id: reveal
                property bool on: false
                visible: !root.noPassword
                anchors.right: parent.right
                anchors.rightMargin: Math.round(22 * root.unit)
                anchors.verticalCenter: parent.verticalCenter
                width: Math.round(40 * root.unit)
                height: width
                opacity: eyeMouse.pressed ? 0.6 : 1
                Shape {
                    anchors.centerIn: parent
                    width: 24; height: 24
                    scale: reveal.width / 24
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        fillColor: "#FFFFFF"
                        strokeColor: "transparent"
                        fillRule: ShapePath.OddEvenFill
                        PathSvg { path: "M12 5.5 C6.8 5.5 3.2 9.4 2 12 C3.2 14.6 6.8 18.5 12 18.5 C17.2 18.5 20.8 14.6 22 12 C20.8 9.4 17.2 5.5 12 5.5 Z M12 8.6 A3.4 3.4 0 1 1 11.99 8.6 Z" }
                    }
                    ShapePath {
                        strokeColor: reveal.on ? "#FFFFFF" : "transparent"
                        strokeWidth: 2.2
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap
                        PathSvg { path: "M4 20 L20 4" }
                    }
                }
                MouseArea {
                    id: eyeMouse
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: { reveal.on = !reveal.on; password.forceActiveFocus(); }
                }
            }

            // no password needed: a single unlock button
            RoundButton {
                anchors.centerIn: parent
                visible: root.noPassword
                size: Math.round(56 * root.unit)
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
            Layout.preferredHeight: Math.round(20 * root.unit)
            text: root.message
            color: "#FFFFFF"
            opacity: text.length > 0 ? 0.9 : 0
            font.family: root.fontFamily
            font.pixelSize: Math.round(16 * root.unit)
            Behavior on opacity { NumberAnimation { duration: 200 } }
        }
    }

    Component.onCompleted: password.forceActiveFocus()
}

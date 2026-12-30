/*
 * Lunaria login screen for SDDM (Qt 6, SDDM 0.21+), matching the Lunaria
 * lock screen: a huge clock at the top of the wallpaper, the user (picture
 * and name side by side) above a wide glass password field with an eye
 * button, round buttons in the corners (session and user on the left,
 * restart and shut down on the right).
 */
import QtQml
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Effects
import QtQuick.Shapes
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
    Repeater {
        model: userModel
        delegate: Item {
            required property int index
            required property string name
            required property string realName
            required property string icon
            Component.onCompleted: update()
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
    property string sessionName: ""
    Repeater {
        model: sessionModel
        delegate: Item {
            required property int index
            required property string name
            Component.onCompleted: update()
            function update() {
                if (index === root.sessionIndex) {
                    root.sessionName = name;
                }
            }
            Connections {
                target: root
                function onSessionIndexChanged() { update(); }
            }
        }
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.waiting = false;
            root.message = "Wrong password";
            password.text = "";
            shake.restart();
            password.forceActiveFocus();
        }
        function onLoginSucceeded() {
            root.message = "";
        }
    }

    Timer {
        interval: 5000
        running: root.message.length > 0
        onTriggered: root.message = ""
    }

    function login() {
        if (root.waiting) {
            return;
        }
        root.waiting = true;
        root.message = "";
        sddm.login(root.userName, password.text, root.sessionIndex);
    }

    Image {
        anchors.fill: parent
        source: config.background || "background.png"
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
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
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Math.round(root.height * 0.05)
        spacing: Math.round(22 * root.unit)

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
                    text: (root.realName || root.userName || "?").charAt(0).toUpperCase()
                    color: "#FFFFFF"
                    font.family: root.fontFamily
                    font.pixelSize: Math.round(avatar.width * 0.45)
                    font.weight: Font.DemiBold
                }
                Image {
                    id: face
                    anchors.fill: parent
                    anchors.margins: avatar.border.width
                    source: root.userIcon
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
                text: root.realName || root.userName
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
                echoMode: reveal.on ? TextInput.Normal : TextInput.Password
                passwordCharacter: "●"
                placeholderText: "Password"
                placeholderTextColor: Qt.rgba(1, 1, 1, 0.6)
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
                Keys.onReturnPressed: root.login()
                Keys.onEnterPressed: root.login()
                Component.onCompleted: forceActiveFocus()
            }

            // eye: show or hide the password
            Item {
                id: reveal
                property bool on: false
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
            text: root.message || (keyboard.capsLock ? "Caps Lock is on" : "")
            color: "#FFFFFF"
            opacity: text.length > 0 ? 0.9 : 0
            font.family: root.fontFamily
            font.pixelSize: 14
            Behavior on opacity { NumberAnimation { duration: 200 } }
        }
    }

    // bottom left: session and user
    Row {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 28
        spacing: 12

        RoundButton {
            id: sessionButton
            visible: sessionModel.rowCount() > 1
            glyph: "M4 5 H20 V15 H4 Z M9 19 H15 M12 15 V19"
            onClicked: root.sessionIndex = (root.sessionIndex + 1) % sessionModel.rowCount()
        }
        RoundButton {
            visible: userModel.rowCount() > 1
            glyph: "M12 12 a4 4 0 1 0 0.01 0 M5 20 C5 15.5 19 15.5 19 20"
            onClicked: root.userIndex = (root.userIndex + 1) % userModel.rowCount()
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: sessionButton.visible
            text: root.sessionName
            color: "#FFFFFF"
            opacity: 0.85
            font.family: root.fontFamily
            font.pixelSize: 14
        }
    }

    // bottom right: restart and shut down
    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 28
        spacing: 12

        RoundButton {
            visible: sddm.canReboot
            glyph: "M19 12 A7 7 0 1 1 16.5 6.6 M17 3 V7 H13"
            onClicked: sddm.reboot()
        }
        RoundButton {
            visible: sddm.canPowerOff
            glyph: "M12 3 V11 M7.5 6.5 A7 7 0 1 0 16.5 6.5"
            onClicked: sddm.powerOff()
        }
    }
}

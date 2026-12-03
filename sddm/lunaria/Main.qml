/*
 * Lunaria login screen for SDDM (Qt 6, SDDM 0.21+), matching the Lunaria
 * lock screen: a large clock on the wallpaper, the user and a glass password
 * pill at the bottom, round buttons in the corners (session and user on the
 * left, restart and shut down on the right).
 */
import QtQml
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Effects

Rectangle {
    id: root

    readonly property string fontFamily: config.font || "DM Sans"
    readonly property color accent: config.accent || "#2F7BF5"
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
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round(root.height * 0.08)
        style: config.clockStyle || "classic"
        fontFamily: root.fontFamily
        size: Math.round(Math.min(root.height * 0.14, 136) * 0.9)
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: Qt.rgba(0, 0, 0, 0.35)
            shadowBlur: 0.6
            shadowVerticalOffset: 2
        }
    }

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Math.round(root.height * 0.08)
        spacing: 14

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
                text: (root.realName || root.userName || "?").charAt(0).toUpperCase()
                color: "#FFFFFF"
                font.family: root.fontFamily
                font.pixelSize: 36
                font.weight: Font.DemiBold
            }
            Image {
                id: face
                anchors.fill: parent
                anchors.margins: 2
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
            Layout.alignment: Qt.AlignHCenter
            text: root.realName || root.userName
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
                Keys.onReturnPressed: root.login()
                Keys.onEnterPressed: root.login()
                Component.onCompleted: forceActiveFocus()
            }

            RoundButton {
                anchors.right: parent.right
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                size: 34
                filled: true
                glyph: "M9 6 L15 12 L9 18"
                onClicked: root.login()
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

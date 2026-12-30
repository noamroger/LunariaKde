// Wide frosted password field with an eye to show what you typed.
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Shapes

FocusScope {
    id: field
    property real unit: 1
    property string fontFamily: "DM Sans"
    property string placeholder: ""
    property bool busy: false           // the password is being checked
    property alias text: input.text
    property alias picture: glass.picture
    property alias track: glass.track
    signal accepted()
    signal escaped()
    signal typed()
    signal touched()                    // with a finger: an on-screen keyboard may help

    implicitWidth: Math.round(720 * unit)
    implicitHeight: Math.round(64 * unit)

    function reject() {
        input.text = "";
        if (!Theme.still) {
            shake.restart();
        }
    }
    function hidePassword() { eye.on = false; }

    Item {
        id: body
        width: parent.width
        height: parent.height

        Frost {
            id: glass
            anchors.fill: parent
            rimWidth: Math.max(1, Math.round(2 * field.unit))
            rimStrength: input.activeFocus ? 0.45 : 0.26
        }
        QQC2.TextField {
            id: input
            anchors.fill: parent
            focus: true
            enabled: !field.busy
            opacity: field.busy ? 0.6 : 1
            echoMode: eye.on ? TextInput.Normal : TextInput.Password
            passwordCharacter: "●"
            inputMethodHints: Qt.ImhHiddenText | Qt.ImhSensitiveData | Qt.ImhNoAutoUppercase | Qt.ImhNoPredictiveText
            placeholderText: field.placeholder
            placeholderTextColor: Qt.rgba(1, 1, 1, 0.65)
            color: "#FFFFFF"
            selectionColor: Theme.accent
            selectedTextColor: "#FFFFFF"
            font.family: field.fontFamily
            font.pixelSize: Math.round(22 * field.unit)
            leftPadding: Math.round(30 * field.unit)
            rightPadding: Math.round(72 * field.unit)
            verticalAlignment: TextInput.AlignVCenter
            background: null
            Accessible.name: field.placeholder
            Keys.onReturnPressed: field.accepted()
            Keys.onEnterPressed: field.accepted()
            Keys.onEscapePressed: field.escaped()
            Keys.onPressed: event => {
                field.typed();
                event.accepted = false;
            }
        }
        TapHandler {
            acceptedDevices: PointerDevice.TouchScreen
            gesturePolicy: TapHandler.ReleaseWithinBounds
            grabPermissions: PointerHandler.ApprovesTakeOverByAnything
            onTapped: field.touched()
        }
        Item {
            id: eye
            property bool on: false
            anchors.right: parent.right
            anchors.rightMargin: Math.round(22 * field.unit)
            anchors.verticalCenter: parent.verticalCenter
            width: Math.round(40 * field.unit)
            height: width
            opacity: eyeMouse.pressed ? 0.6 : 1
            Shape {
                anchors.centerIn: parent
                width: 24; height: 24
                scale: eye.width / 24
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    fillColor: "#FFFFFF"
                    strokeColor: "transparent"
                    fillRule: ShapePath.OddEvenFill
                    PathSvg { path: "M12 5.5 C6.8 5.5 3.2 9.4 2 12 C3.2 14.6 6.8 18.5 12 18.5 C17.2 18.5 20.8 14.6 22 12 C20.8 9.4 17.2 5.5 12 5.5 Z M12 8.6 A3.4 3.4 0 1 1 11.99 8.6 Z" }
                }
                ShapePath {
                    strokeColor: eye.on ? "#FFFFFF" : "transparent"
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
                onClicked: { eye.on = !eye.on; input.forceActiveFocus(); }
            }
        }
    }
    SequentialAnimation {
        id: shake
        NumberAnimation { target: body; property: "x"; to: -10; duration: 50 }
        NumberAnimation { target: body; property: "x"; to: 10; duration: 80 }
        NumberAnimation { target: body; property: "x"; to: -6; duration: 70 }
        NumberAnimation { target: body; property: "x"; to: 0; duration: 60 }
    }
}

// Who is logging in or leaving: round picture (or initial) and name, side by side.
import QtQuick
import QtQuick.Effects

Row {
    id: badge
    property string name: ""
    property url picture: ""
    property real unit: 1
    property string fontFamily: "DM Sans"

    spacing: Math.round(16 * unit)

    Rectangle {
        id: avatar
        anchors.verticalCenter: parent.verticalCenter
        width: Math.round(64 * badge.unit)
        height: width
        radius: width / 2
        color: Theme.accent
        border.width: Math.max(2, Math.round(3 * badge.unit))
        border.color: "#FFFFFF"
        Text {
            anchors.centerIn: parent
            visible: face.status !== Image.Ready
            text: (badge.name || "?").charAt(0).toUpperCase()
            color: "#FFFFFF"
            font.family: badge.fontFamily
            font.pixelSize: Math.round(avatar.width * 0.45)
            font.weight: Font.DemiBold
        }
        Image {
            id: face
            anchors.fill: parent
            anchors.margins: avatar.border.width
            source: badge.picture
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
        text: badge.name
        textFormat: Text.PlainText
        color: "#FFFFFF"
        font.family: badge.fontFamily
        font.pixelSize: Math.round(44 * badge.unit)
        font.weight: Font.Medium
    }
}

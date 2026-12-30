// A pill with a word: plain, or filled with the accent ("primary").
import QtQuick
import org.kde.kirigami as Kirigami
import "lunaria"

Rectangle {
    id: button
    required property var look
    property string text: ""
    property bool primary: false
    signal clicked()

    implicitWidth: word.implicitWidth + Kirigami.Units.largeSpacing * 4
    implicitHeight: 34
    radius: height / 2
    color: primary ? area.containsMouse ? Qt.darker(look.accentFill, 1.12) : look.accentFill
                   : Qt.rgba(look.text.r, look.text.g, look.text.b, area.containsMouse ? 0.13 : 0.08)
    opacity: enabled ? 1 : 0.45
    scale: area.pressed ? 0.96 : 1
    activeFocusOnTab: true
    Behavior on color { ColorAnimation { duration: Theme.durationHover } }
    Behavior on scale { NumberAnimation { duration: Theme.durationPress; easing.type: Easing.OutCubic } }
    Accessible.role: Accessible.Button
    Accessible.name: text
    Accessible.onPressAction: clicked()
    Keys.onSpacePressed: clicked()
    Keys.onReturnPressed: clicked()
    FocusRing { look: button.look; target: button }
    Text {
        id: word
        anchors.centerIn: parent
        text: button.text
        color: button.primary ? "#FFFFFF" : button.look.text
        font.pointSize: Kirigami.Theme.defaultFont.pointSize
        font.weight: Font.Medium
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
}

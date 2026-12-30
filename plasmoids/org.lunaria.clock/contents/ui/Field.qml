// Search field on glass.
import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import "lunaria"

Rectangle {
    id: field
    property alias text: input.text
    property string placeholder: ""
    signal accepted()
    signal cancelled()
    function start() { input.text = ""; input.forceActiveFocus(); }

    implicitHeight: Math.round(Kirigami.Units.gridUnit * 1.8)
    radius: height / 2
    color: Qt.rgba(0, 0, 0, 0.25)
    border.width: input.activeFocus ? 2 : 1
    border.color: input.activeFocus ? Theme.accent : Qt.rgba(1, 1, 1, 0.16)

    Kirigami.Icon {
        id: lens
        anchors { left: parent.left; leftMargin: field.height * 0.35; verticalCenter: parent.verticalCenter }
        width: Kirigami.Units.iconSizes.small; height: width
        source: "edit-find-symbolic"
        color: Theme.glassText
        isMask: true
        opacity: 0.7
    }
    TextInput {
        id: input
        anchors { left: lens.right; right: parent.right; margins: Kirigami.Units.smallSpacing * 2; verticalCenter: parent.verticalCenter }
        color: Theme.glassText
        selectionColor: Theme.accent
        selectedTextColor: Theme.glassText
        font: Kirigami.Theme.defaultFont
        clip: true
        activeFocusOnTab: true
        Accessible.role: Accessible.EditableText
        Accessible.name: field.placeholder
        onAccepted: field.accepted()
        Keys.onEscapePressed: field.cancelled()
        PlasmaComponents.Label {
            anchors.fill: parent
            visible: input.text === ""
            text: field.placeholder
            color: Theme.glassText
            opacity: 0.55
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
        }
    }
}

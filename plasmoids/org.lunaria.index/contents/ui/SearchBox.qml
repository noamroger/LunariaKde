// "Search anything": magnifier, text, clear button.
import QtQuick
import QtQuick.Templates as T
import org.kde.plasma.components as PC3
import org.kde.kirigami as Kirigami
import "lunaria"

T.TextField {
    id: field
    property string clearText

    readonly property real gu: Kirigami.Units.gridUnit

    implicitHeight: Math.round(gu * 2.1)
    leftPadding: Math.round(gu * 2.1)
    rightPadding: Math.round(gu * 2)
    verticalAlignment: TextInput.AlignVCenter
    color: Theme.glassText
    placeholderTextColor: Qt.rgba(1, 1, 1, 0.62)
    selectionColor: Theme.accent
    selectedTextColor: "#FFFFFF"
    selectByMouse: true
    inputMethodHints: Qt.ImhNoPredictiveText
    Accessible.name: placeholderText
    Accessible.searchEdit: true

    background: FieldBackground { }

    Kirigami.Icon {
        x: Math.round(field.gu * 0.6)
        anchors.verticalCenter: parent.verticalCenter
        width: Kirigami.Units.iconSizes.small * 1.125
        height: width
        source: "search"
        fallback: "system-search-symbolic"
    }
    PC3.Label {
        anchors.fill: parent
        leftPadding: field.leftPadding
        verticalAlignment: Text.AlignVCenter
        visible: field.length === 0 && field.preeditText.length === 0
        text: field.placeholderText
        color: field.placeholderTextColor
        elide: Text.ElideRight
    }
    PC3.ToolButton {
        anchors.right: parent.right
        anchors.rightMargin: Math.round(field.gu * 0.2)
        anchors.verticalCenter: parent.verticalCenter
        width: Math.round(field.gu * 1.6)
        height: width
        visible: field.length > 0
        focusPolicy: Qt.NoFocus
        icon.name: "edit-clear-locationbar-rtl"
        display: PC3.AbstractButton.IconOnly
        text: field.clearText
        onClicked: field.clear()
    }
}

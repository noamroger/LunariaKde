// Password field of a Wi-Fi network, with "Connect" and "Cancel".
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import "lunaria"

ColumnLayout {
    id: row
    property bool wep: false
    signal accepted(string password)
    signal cancelled()
    readonly property bool valid: wep ? /^(?:.{5}|[0-9a-fA-F]{10}|.{13}|[0-9a-fA-F]{26})$/.test(field.text)
                                      : field.text.length >= 8 && field.text.length <= 64
    function submit() { if (valid) accepted(field.text); }
    spacing: Kirigami.Units.smallSpacing * 1.5

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: Math.round(Kirigami.Units.gridUnit * 1.9)
        radius: Theme.radiusField
        color: Qt.rgba(0, 0, 0, 0.25)
        border.width: 1
        border.color: field.activeFocus ? Theme.accentHover : Qt.rgba(1, 1, 1, 0.2)
        TextInput {
            id: field
            anchors.fill: parent
            anchors.leftMargin: Kirigami.Units.largeSpacing * 1.5
            anchors.rightMargin: eye.width + Kirigami.Units.smallSpacing
            verticalAlignment: TextInput.AlignVCenter
            color: Theme.glassText
            selectionColor: Theme.accent
            font: Kirigami.Theme.defaultFont
            clip: true
            echoMode: eye.shown ? TextInput.Normal : TextInput.Password
            inputMethodHints: Qt.ImhNoPredictiveText | Qt.ImhSensitiveData
            Accessible.name: i18n("Password")
            onAccepted: row.submit()
            Keys.onEscapePressed: row.cancelled()
            Component.onCompleted: forceActiveFocus()
        }
        PlasmaComponents.Label {
            anchors.verticalCenter: parent.verticalCenter
            x: field.anchors.leftMargin
            visible: field.text === ""
            text: i18n("Password")
            color: Qt.rgba(1, 1, 1, 0.6)
        }
        IconButton {
            id: eye
            property bool shown: false
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.rightMargin: 2
            height: parent.height - 4; width: height
            flat: true
            icon: shown ? "view-hidden-symbolic" : "view-visible-symbolic"
            label: shown ? i18n("Hide the password") : i18n("Show the password")
            onClicked: shown = !shown
        }
    }
    RowLayout {
        Layout.alignment: Qt.AlignRight
        spacing: Kirigami.Units.smallSpacing * 1.5
        TextButton { text: i18n("Cancel"); onClicked: row.cancelled() }
        TextButton { text: i18n("Connect"); primary: true; enabled: row.valid; onClicked: row.submit() }
    }
}

// A page of the control center: back arrow, title, switch or action, content.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCMUtils
import org.kde.plasma.components as PlasmaComponents
import "lunaria"

ColumnLayout {
    id: page
    property string title
    property string kcm              // settings page behind the gear
    property bool switchable: false
    property bool on: false
    default property alias content: body.data
    property alias actions: actions.data
    signal toggled()
    signal back()
    signal closeRequested()

    spacing: Kirigami.Units.smallSpacing * 2
    Component.onCompleted: backButton.forceActiveFocus()
    Keys.onEscapePressed: back()

    RowLayout {
        spacing: Kirigami.Units.smallSpacing * 2
        IconButton {
            id: backButton
            icon: "go-previous-symbolic"
            label: i18n("Back")
            onClicked: page.back()
        }
        PlasmaComponents.Label {
            Layout.fillWidth: true
            text: page.title
            color: Theme.glassText
            font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.2
            font.weight: Font.DemiBold
            elide: Text.ElideRight
        }
        RowLayout { id: actions; spacing: Kirigami.Units.smallSpacing }
        IconButton {
            visible: page.kcm !== ""
            icon: "configure-symbolic"
            label: i18n("Open the settings")
            flat: true
            onClicked: {
                KCMUtils.KCMLauncher.openSystemSettings(page.kcm);
                page.closeRequested();
            }
        }
        GlassSwitch {
            visible: page.switchable
            label: page.title
            checked: page.on
            onToggled: page.toggled()
        }
    }
    ColumnLayout {
        id: body
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: Kirigami.Units.smallSpacing * 1.5
    }
}

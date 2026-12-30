// Icon, slider and percentage. While you drag, the knob follows the pointer
// and not the value that comes back from the system a little later.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import "lunaria"

RowLayout {
    id: row
    property string icon
    property string iconLabel
    property string label
    property real value: 0
    property bool dimmed: false      // muted
    property bool iconActive: true   // the icon is a button
    property bool hasPage: false
    signal moved(real value)
    signal iconClicked()
    signal opened()

    spacing: Kirigami.Units.smallSpacing * 1.5

    property real held: 0
    readonly property real shown: slider.pressed || settle.running ? held : value
    Timer { id: settle; interval: 400 }

    IconButton {
        icon: row.icon
        label: row.iconLabel
        flat: true
        interactive: row.iconActive
        onClicked: row.iconClicked()
    }
    GlassSlider {
        id: slider
        Layout.fillWidth: true
        implicitHeight: Math.round(Kirigami.Units.gridUnit * 1.5)
        label: row.label
        value: row.shown
        fill: row.dimmed ? Qt.rgba(1, 1, 1, 0.3) : Theme.accent
        onMoved: v => {
            row.held = v;
            settle.restart();
            row.moved(v);
        }
    }
    PlasmaComponents.Label {
        Layout.preferredWidth: Kirigami.Units.gridUnit * 1.9
        text: i18n("%1%", Math.round(row.shown * 100))
        color: Qt.rgba(1, 1, 1, 0.75)
        font: Kirigami.Theme.smallFont
        horizontalAlignment: Text.AlignRight
    }
    IconButton {
        visible: row.hasPage
        implicitWidth: Math.round(Kirigami.Units.gridUnit * 1.5)
        flat: true
        iconSize: Kirigami.Units.iconSizes.small
        icon: "go-next-symbolic"
        Accessible.name: i18n("%1: more", row.label)
        onClicked: row.opened()
    }
}

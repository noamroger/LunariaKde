// Brightness of each screen.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import "lunaria"

Page {
    id: page
    required property var brightness
    title: i18n("Brightness")
    kcm: "kcm_kscreen"

    Repeater {
        model: page.brightness.displays
        delegate: Rectangle {
            id: card
            required property var model
            Layout.fillWidth: true
            implicitHeight: content.implicitHeight + Kirigami.Units.largeSpacing * 1.6
            radius: Theme.radiusCard
            color: Qt.rgba(1, 1, 1, 0.05)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.07)
            ColumnLayout {
                id: content
                anchors.left: parent.left; anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.margins: Kirigami.Units.smallSpacing * 2
                spacing: 0
                PlasmaComponents.Label {
                    Layout.leftMargin: Kirigami.Units.smallSpacing
                    text: card.model.label
                    color: Theme.glassText
                    font.weight: Font.Medium
                }
                SliderRow {
                    Layout.fillWidth: true
                    icon: card.model.isInternal ? "brightness-high-symbolic" : "video-display-symbolic"
                    iconActive: false
                    label: i18n("Brightness of %1", card.model.label)
                    value: card.model.brightness / Math.max(1, card.model.maxBrightness)
                    onMoved: v => page.brightness.setLevel(card.model, v)
                }
            }
        }
    }
    Item { Layout.fillHeight: true }
}

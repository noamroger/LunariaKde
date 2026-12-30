// Centred note for a page that has nothing to show.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import "lunaria"

Item {
    property alias icon: symbol.source
    property alias text: label.text
    Layout.fillWidth: true
    Layout.fillHeight: true
    Column {
        anchors.centerIn: parent
        width: parent.width * 0.8
        spacing: Kirigami.Units.largeSpacing
        Kirigami.Icon {
            id: symbol
            anchors.horizontalCenter: parent.horizontalCenter
            width: Kirigami.Units.iconSizes.medium; height: width
            color: Qt.rgba(1, 1, 1, 0.5)
            isMask: true
        }
        PlasmaComponents.Label {
            id: label
            width: parent.width
            color: Qt.rgba(1, 1, 1, 0.7)
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
        }
    }
}

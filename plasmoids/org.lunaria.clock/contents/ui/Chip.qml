// Small text button, for the panel of the clock.
import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import "lunaria"

Rectangle {
    id: chip
    property alias text: label.text
    property bool checked: false
    signal clicked()

    implicitWidth: label.implicitWidth + Kirigami.Units.gridUnit
    implicitHeight: Math.round(Kirigami.Units.gridUnit * 1.45)
    radius: height / 2
    color: checked ? Theme.accent : Qt.rgba(1, 1, 1, area.containsMouse ? 0.18 : 0.08)
    border.width: activeFocus ? 2 : 0
    border.color: checked ? Theme.glassText : Theme.accentHover
    activeFocusOnTab: true
    Behavior on color { ColorAnimation { duration: Theme.durationHover } }

    Accessible.role: Accessible.Button
    Accessible.name: text
    Accessible.onPressAction: clicked()
    Keys.onSpacePressed: clicked()
    Keys.onReturnPressed: clicked()

    PlasmaComponents.Label {
        id: label
        anchors.centerIn: parent
        width: Math.min(implicitWidth, chip.width - Kirigami.Units.smallSpacing)
        elide: Text.ElideRight
        color: Theme.glassText
        font.weight: Font.Medium
        font.pointSize: Kirigami.Theme.smallFont.pointSize * 1.05
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: chip.clicked()
    }
}

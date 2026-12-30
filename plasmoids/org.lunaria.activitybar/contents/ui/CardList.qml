// Scrolling list of rows, with a thin bar while there is more to see.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

ListView {
    id: list
    Layout.fillWidth: true
    Layout.fillHeight: true
    clip: true
    spacing: Kirigami.Units.smallSpacing * 1.5
    boundsBehavior: Flickable.StopAtBounds
    Rectangle {
        parent: list
        anchors.right: parent.right
        anchors.rightMargin: -Kirigami.Units.smallSpacing
        y: list.visibleArea.yPosition * list.height
        width: 3; radius: 1.5
        height: list.visibleArea.heightRatio * list.height
        color: Qt.rgba(1, 1, 1, 0.3)
        visible: list.visibleArea.heightRatio < 1
    }
}

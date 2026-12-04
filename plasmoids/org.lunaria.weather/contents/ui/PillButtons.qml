// White pill with round icon buttons (top corners of the weather view)
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Rectangle {
    id: pill
    property var buttons: []      // [{icon, tip, action}]
    readonly property real size: Kirigami.Units.gridUnit * 2
    implicitWidth: row.implicitWidth + 8
    implicitHeight: size + 4
    radius: height / 2
    color: Qt.rgba(1, 1, 1, 0.92)
    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 0
        Repeater {
            model: pill.buttons
            MouseArea {
                required property var modelData
                Layout.preferredWidth: pill.size
                Layout.preferredHeight: pill.size
                hoverEnabled: true
                onClicked: modelData.action()
                Rectangle {
                    anchors.fill: parent
                    radius: width / 2
                    color: "#1b2233"
                    opacity: parent.pressed ? 0.12 : parent.containsMouse ? 0.06 : 0
                }
                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: Kirigami.Units.iconSizes.small; height: width
                    source: modelData.icon
                    color: "#1b2233"
                    isMask: true
                }
            }
        }
    }
}

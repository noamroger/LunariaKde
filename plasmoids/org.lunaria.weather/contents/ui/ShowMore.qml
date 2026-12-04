import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

QQC2.Label {
    id: link
    property bool expanded: false
    property bool darkSky: false
    signal clicked()
    text: expanded ? i18n("Show less") : i18n("Show more")
    color: darkSky ? "#9CC3FF" : "#1E5FC9"
    font.weight: Font.Medium
    font.pixelSize: Kirigami.Units.gridUnit * 0.82
    rightPadding: Kirigami.Units.smallSpacing
    bottomPadding: Kirigami.Units.smallSpacing
    opacity: area.containsMouse ? 0.75 : 1
    MouseArea {
        id: area
        anchors.fill: parent
        anchors.margins: -Kirigami.Units.smallSpacing
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: link.clicked()
    }
}

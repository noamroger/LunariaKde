// Finds a city in Plasma's list of time zones.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.private.digitalclock as DigitalClock
import "lunaria"

ColumnLayout {
    id: picker
    property var taken: []
    signal picked(string zone)
    signal cancelled()
    function start() { field.start(); }
    spacing: Kirigami.Units.smallSpacing

    RowLayout {
        Layout.fillWidth: true
        Field {
            id: field
            Layout.fillWidth: true
            placeholder: i18n("City or country")
            onAccepted: if (results.count > 0) picker.picked(results.itemAtIndex(0).timeZoneId)
            onCancelled: picker.cancelled()
        }
        IconButton { icon: "window-close-symbolic"; label: i18n("Cancel"); onClicked: picker.cancelled() }
    }
    ListView {
        id: results
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: DigitalClock.TimeZoneFilterProxy {
            sourceModel: DigitalClock.TimeZoneModel {}
            filterString: field.text
        }
        delegate: Rectangle {
            id: row
            required property string timeZoneId
            required property string city
            required property string region
            readonly property bool usable: timeZoneId !== "Local" && picker.taken.indexOf(timeZoneId) < 0
            width: ListView.view.width
            height: usable ? Math.round(Kirigami.Units.gridUnit * 1.7) : 0
            visible: usable
            radius: Theme.radiusItem
            color: Qt.rgba(1, 1, 1, area.containsMouse ? 0.1 : 0)
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Kirigami.Units.largeSpacing
                anchors.rightMargin: Kirigami.Units.largeSpacing
                PlasmaComponents.Label { text: row.city; color: Theme.glassText; elide: Text.ElideRight; Layout.fillWidth: true }
                PlasmaComponents.Label { text: row.region.split("/").pop(); color: Theme.glassText; opacity: 0.6; font.pointSize: Kirigami.Theme.smallFont.pointSize; elide: Text.ElideRight; Layout.maximumWidth: row.width * 0.5 }
            }
            MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: picker.picked(row.timeZoneId) }
        }
    }
}

// World clocks: the time in other cities, with the difference with here.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import "format.js" as Format
import "lunaria"

Section {
    id: card
    property var clock
    property bool adding: false
    readonly property real gu: Kirigami.Units.gridUnit

    Connections {
        target: card.clock
        function onExpandedChanged() { if (!card.clock.expanded) card.adding = false; }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: card.gu * 0.6
        spacing: card.gu * 0.3

        RowLayout {
            Layout.fillWidth: true
            visible: !card.adding
            PlasmaComponents.Label {
                Layout.fillWidth: true
                Layout.leftMargin: card.gu * 0.3
                text: i18n("World clocks")
                color: Theme.glassText
                font.weight: Font.DemiBold
            }
            IconButton {
                size: card.gu * 1.5
                icon: "list-add-symbolic"
                label: i18n("Add a city")
                onClicked: { card.adding = true; picker.item.start(); }
            }
        }

        // apart: Plasma's list of cities comes from a private module
        Loader {
            id: picker
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: card.adding
            Component.onCompleted: setSource("ZonePicker.qml", { taken: Qt.binding(() => card.clock.zones) })
            Connections {
                target: picker.item
                function onPicked(zone) { card.clock.addZone(zone); card.adding = false; }
                function onCancelled() { card.adding = false; }
            }
        }

        ListView {
            id: list
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: !card.adding && count > 0
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: card.clock.zones
            delegate: Rectangle {
                id: row
                required property string modelData
                // a multiple of 15 minutes in every time zone: the two clocks are not read at the same second
                readonly property int minutes: Math.round((there.dateTime - card.clock.now) / 900000) * 15
                readonly property int days: Format.dayGap(card.clock.now, there.dateTime)
                width: ListView.view.width
                height: Math.floor(card.gu * 2.15)
                radius: Theme.radiusItem
                color: Qt.rgba(1, 1, 1, hover.hovered ? 0.08 : 0)

                ClockSource { id: there; zone: row.modelData }
                HoverHandler { id: hover }
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: card.gu * 0.3
                    anchors.rightMargin: card.gu * 0.3
                    spacing: card.gu * 0.5
                    Kirigami.Icon {
                        readonly property int hour: there.dateTime.getHours()
                        Layout.preferredWidth: card.gu; Layout.preferredHeight: card.gu
                        source: hour >= 7 && hour < 19 ? "weather-clear-symbolic" : "weather-clear-night-symbolic"
                        color: Theme.glassText
                        opacity: 0.7
                        isMask: true
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: -2
                        PlasmaComponents.Label {
                            Layout.fillWidth: true
                            text: Format.city(row.modelData) || row.modelData
                            color: Theme.glassText
                            elide: Text.ElideRight
                        }
                        PlasmaComponents.Label {
                            Layout.fillWidth: true
                            text: {
                                const m = Math.abs(row.minutes);
                                const gap = m === 0 ? i18n("Same time")
                                    : (row.minutes > 0 ? "+" : "−") + Math.floor(m / 60) + " h" + (m % 60 ? " " + m % 60 : "");
                                return (row.days > 0 ? i18n("Tomorrow") : row.days < 0 ? i18n("Yesterday") : i18n("Today")) + " · " + gap;
                            }
                            color: Theme.glassText
                            opacity: 0.6
                            elide: Text.ElideRight
                            font.pointSize: Kirigami.Theme.smallFont.pointSize
                        }
                    }
                    PlasmaComponents.Label {
                        text: card.clock.timeText(there.dateTime)
                        color: Theme.glassText
                        font.pixelSize: card.gu * 1.15
                        font.weight: Font.DemiBold
                        font.features: ({ "tnum": 1 })
                    }
                    IconButton {
                        visible: hover.hovered || activeFocus
                        size: card.gu * 1.3
                        icon: "window-close-symbolic"
                        label: i18n("Remove")
                        onClicked: card.clock.removeZone(row.modelData)
                    }
                }
            }
        }
        PlasmaComponents.Label {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: !card.adding && list.count === 0
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            wrapMode: Text.Wrap
            text: i18n("Add a city to see its time here")
            color: Theme.glassText
            opacity: 0.6
        }
    }
}

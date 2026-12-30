// City list: each city with its weather and local time, an "Add" row that
// turns into a search field (Open-Meteo geocoding), Standby and Settings.
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import "lunaria"
import "weather.js" as W

Rectangle {
    id: bar
    property var w
    signal standby()

    readonly property bool dark: w.darkScheme
    readonly property color ink: dark ? "white" : "#1b2233"
    readonly property color inkSoft: dark ? Qt.rgba(1, 1, 1, 0.6) : Qt.rgba(0.1, 0.13, 0.2, 0.55)
    readonly property color accent: "#2F7BF5"
    readonly property real rowHeight: Kirigami.Units.gridUnit * 2.6

    radius: 16
    color: dark ? "#262d3b" : "#F4F7FB"
    Behavior on color { ColorAnimation { duration: Theme.durationScene; easing.type: Easing.OutCubic } }

    component SideRow: MouseArea {
        id: r
        property string icon
        property string title
        property string detail
        property bool selected: false
        Layout.fillWidth: true
        Layout.preferredHeight: detail !== "" ? bar.rowHeight : bar.rowHeight * 0.85
        hoverEnabled: true
        default property alias trailing: tail.data

        Rectangle {
            anchors.fill: parent
            radius: 12
            color: r.selected ? bar.accent : bar.ink
            opacity: r.selected ? 1 : r.pressed ? 0.1 : r.containsMouse ? 0.05 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.durationHover; easing.type: Easing.OutCubic } }
        }
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Kirigami.Units.largeSpacing
            anchors.rightMargin: Kirigami.Units.largeSpacing
            spacing: Kirigami.Units.largeSpacing
            Kirigami.Icon {
                Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                Layout.preferredHeight: Layout.preferredWidth
                source: r.icon
                color: r.selected ? "white" : bar.ink
                isMask: true
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                QQC2.Label {
                    Layout.fillWidth: true
                    text: r.title
                    elide: Text.ElideRight
                    color: r.selected ? "white" : bar.ink
                    font.pixelSize: Kirigami.Units.gridUnit * 0.9
                    font.weight: Font.Medium
                }
                QQC2.Label {
                    Layout.fillWidth: true
                    visible: r.detail !== ""
                    text: r.detail
                    elide: Text.ElideRight
                    color: r.selected ? Qt.rgba(1, 1, 1, 0.8) : bar.inkSoft
                    font.pixelSize: Kirigami.Units.gridUnit * 0.68
                }
            }
            RowLayout {
                id: tail
                spacing: Kirigami.Units.smallSpacing
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.largeSpacing
        anchors.topMargin: Kirigami.Units.largeSpacing * 1.5
        spacing: Kirigami.Units.smallSpacing

        QQC2.Label {
            Layout.leftMargin: Kirigami.Units.smallSpacing
            Layout.bottomMargin: Kirigami.Units.largeSpacing
            text: i18n("Weather")
            color: bar.ink
            font.pixelSize: Kirigami.Units.gridUnit * 1.1
            font.weight: Font.Bold
        }

        // ---------------------------------------------------------- cities
        Flickable {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentHeight: list.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: list
                width: parent.width
                spacing: Kirigami.Units.smallSpacing

                Repeater {
                    model: bar.w.cities
                    SideRow {
                        id: cityRow
                        required property var modelData
                        required property int index
                        readonly property var d: bar.w.weatherOf(modelData)
                        icon: index === 0 ? "mark-location" : "globe"
                        title: modelData.name
                        detail: d ? W.clock(bar.w.now, d.offset) : (modelData.region || "")
                        selected: index === bar.w.current
                        onClicked: bar.w.select(index)

                        // remove button, on hover
                        MouseArea {
                            id: remove
                            visible: bar.w.cities.length > 1 && cityRow.containsMouse
                            Layout.preferredWidth: Kirigami.Units.iconSizes.small
                            Layout.preferredHeight: Layout.preferredWidth
                            onClicked: bar.w.removeCity(cityRow.index)
                            Kirigami.Icon {
                                anchors.fill: parent
                                source: "window-close"
                                isMask: true
                                color: cityRow.selected ? "white" : bar.ink
                                opacity: remove.containsMouse ? 1 : 0.6
                            }
                            hoverEnabled: true
                            QQC2.ToolTip.visible: containsMouse
                            QQC2.ToolTip.text: i18n("Remove %1", cityRow.modelData.name)
                        }
                        WeatherIcon {
                            visible: !!cityRow.d && !remove.visible
                            Layout.preferredWidth: Kirigami.Units.iconSizes.small
                            Layout.preferredHeight: Layout.preferredWidth
                            code: cityRow.d ? cityRow.d.code : 0
                            isDay: cityRow.d ? cityRow.d.isDay : true
                        }
                        QQC2.Label {
                            visible: !!cityRow.d
                            text: cityRow.d ? W.deg(cityRow.d.temp) : ""
                            color: cityRow.selected ? "white" : bar.ink
                            font.pixelSize: Kirigami.Units.gridUnit * 0.85
                            font.weight: Font.Medium
                        }
                    }
                }

                // ----------------------------------------------------- add
                SideRow {
                    visible: !search.visible
                    icon: "list-add"
                    title: i18n("Add")
                    onClicked: bar.startAdd()
                }

                ColumnLayout {
                    id: search
                    visible: false
                    Layout.fillWidth: true
                    spacing: Kirigami.Units.smallSpacing
                    property var results: []
                    property bool busy: false
                    property bool error: false

                    QQC2.TextField {
                        id: field
                        Layout.fillWidth: true
                        placeholderText: i18n("Search a city")
                        color: bar.ink
                        placeholderTextColor: bar.inkSoft
                        leftPadding: Kirigami.Units.largeSpacing
                        topPadding: Kirigami.Units.smallSpacing * 2
                        bottomPadding: Kirigami.Units.smallSpacing * 2
                        background: Rectangle {
                            radius: 12
                            color: bar.dark ? Qt.rgba(1, 1, 1, 0.08) : "white"
                            border.width: field.activeFocus ? 2 : 1
                            border.color: field.activeFocus ? bar.accent : Qt.rgba(0.5, 0.55, 0.65, 0.3)
                        }
                        onTextChanged: lookup.restart()
                        Keys.onEscapePressed: search.visible = false
                        onAccepted: if (search.results.length) bar.pick(search.results[0])
                    }
                    Timer {
                        id: lookup
                        interval: 350
                        onTriggered: bar.geocode(field.text)
                    }
                    Repeater {
                        model: search.results
                        SideRow {
                            required property var modelData
                            icon: "globe"
                            title: modelData.name
                            detail: [modelData.admin1, modelData.country].filter((x) => !!x).join(", ")
                            onClicked: bar.pick(modelData)
                        }
                    }
                    QQC2.Label {
                        Layout.fillWidth: true
                        Layout.leftMargin: Kirigami.Units.smallSpacing
                        visible: field.text.length > 1 && !search.busy && search.results.length === 0
                        text: search.error ? i18n("Can't reach Open-Meteo") : i18n("No city found")
                        color: bar.inkSoft
                        wrapMode: Text.WordWrap
                    }
                    SideRow {
                        icon: "dialog-cancel"
                        title: i18n("Cancel")
                        onClicked: search.visible = false
                    }
                }
            }
        }

        // ------------------------------------------------------- bottom
        SideRow {
            icon: "window"
            title: i18n("Standby")
            onClicked: bar.standby()
        }
        SideRow {
            icon: "configure"
            title: i18n("Settings")
            onClicked: Plasmoid.internalAction("configure").trigger()
        }
    }

    function startAdd() {
        search.visible = true;
        field.text = "";
        field.forceActiveFocus();
    }
    function geocode(text) {
        if (text.trim().length < 2) {
            search.results = [];
            return;
        }
        search.busy = true;
        const xhr = new XMLHttpRequest();
        xhr.onreadystatechange = function () {
            if (xhr.readyState !== XMLHttpRequest.DONE) return;
            search.busy = false;
            search.error = xhr.status !== 200;
            try {
                search.results = (JSON.parse(xhr.responseText).results || []).slice(0, 5);
            } catch (e) {
                search.results = [];
            }
        };
        xhr.open("GET", Plasmoid.configuration.geocodingUrl + "?count=5&format=json&name="
                 + encodeURIComponent(text.trim()) + "&language=" + Qt.locale().name.split("_")[0]);
        xhr.send();
    }
    function pick(r) {
        search.visible = false;
        w.addCity({ name: r.name, region: r.country || "", lat: r.latitude, lon: r.longitude });
    }
}

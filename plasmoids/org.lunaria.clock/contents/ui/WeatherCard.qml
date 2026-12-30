// The weather of one place, now and for the next hours. Data: Open-Meteo, as
// in the Lunaria weather widget, whose code and icons are used here. Nothing is
// requested before a place is chosen.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import "../../../org.lunaria.weather/contents/ui" as Weather
import "../../../org.lunaria.weather/contents/ui/weather.js" as W
import "format.js" as Format
import "lunaria"

Section {
    id: card
    property var clock
    readonly property var conf: clock.conf
    readonly property real gu: Kirigami.Units.gridUnit

    readonly property var place: {
        try { return JSON.parse(conf.weatherPlace); } catch (e) { return null; }
    }
    readonly property bool fahrenheit: conf.temperatureUnit === 2
        || (conf.temperatureUnit === 0 && Qt.locale().measurementSystem === Locale.ImperialUSSystem)
    property var data_: null
    property bool failed: false
    property double fetched: 0
    property bool searching: false

    // The answer to an old request must not replace the one to a newer.
    property int request: 0
    function fetch() {
        if (!place) return;
        const id = ++request;
        get(conf.forecastUrl + "?latitude=" + place.lat + "&longitude=" + place.lon
            + "&current=temperature_2m,apparent_temperature,weather_code,is_day"
            + "&hourly=temperature_2m,weather_code,is_day"
            + "&daily=weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset"
            + "&timezone=auto&forecast_days=2" + (fahrenheit ? "&temperature_unit=fahrenheit" : ""), (answer) => {
            if (id !== request) return;
            try { data_ = W.parse(answer); failed = false; fetched = Date.now(); } catch (e) { failed = true; }
        });
    }
    // calls back with the parsed answer, or null
    function get(url, callback) {
        const xhr = new XMLHttpRequest();
        xhr.onreadystatechange = () => {
            if (xhr.readyState !== XMLHttpRequest.DONE) return;
            let answer = null;
            if (xhr.status === 200) try { answer = JSON.parse(xhr.responseText); } catch (e) {}
            callback(answer);
        };
        xhr.open("GET", url);
        xhr.send();
    }
    function reload() { data_ = null; failed = false; fetch(); }
    onPlaceChanged: reload()
    onFahrenheitChanged: reload()
    // only while the panel is open, and at most every 15 minutes
    readonly property bool stale: clock.expanded && clock.now - fetched > 15 * 60000
    onStaleChanged: if (stale) fetch()

    // ------------------------------------------------------- choose a place
    property var results: []
    property string note: ""
    property int search: 0
    function find(text) {
        const id = ++search;
        results = [];
        note = "";
        if (text.trim().length < 2) return;
        get(conf.geocodingUrl + "?name=" + encodeURIComponent(text.trim()) + "&count=3&format=json&language="
            + Qt.locale().name.split("_")[0].toLowerCase(), (answer) => {
            if (id !== search) return;
            results = (answer && answer.results) || [];
            note = !answer ? i18n("Can't reach Open-Meteo") : results.length ? "" : i18n("No city found");
        });
    }
    function choose(r) {
        conf.weatherPlace = JSON.stringify({ name: r.name, lat: r.latitude, lon: r.longitude });
        searching = false;
    }
    function startSearch() { results = []; note = ""; searching = true; field.start(); }
    Connections {
        target: card.clock
        function onExpandedChanged() { if (!card.clock.expanded) card.searching = false; }
    }

    // --------------------------------------------------------------- views
    ColumnLayout {
        anchors.centerIn: parent
        visible: !card.searching && (!card.place || !card.data_)
        spacing: card.gu * 0.5
        PlasmaComponents.Label {
            Layout.alignment: Qt.AlignHCenter
            text: !card.place ? i18n("Weather") : card.failed ? i18n("Can't reach Open-Meteo") : i18n("Loading the weather…")
            color: Theme.glassText
            font.weight: Font.DemiBold
        }
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            visible: !card.place
            // the city of the time zone is a good guess; it is looked up on click
            Chip {
                id: guess
                readonly property string city: Format.city(card.clock.systemZone)
                visible: city !== ""
                text: city
                onClicked: { card.startSearch(); field.text = city; }
            }
            Chip { text: guess.visible ? i18n("Another city") : i18n("Choose a city"); onClicked: card.startSearch() }
        }
        Chip { Layout.alignment: Qt.AlignHCenter; visible: !!card.place && card.failed; text: i18n("Try again"); onClicked: card.reload() }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: card.gu * 0.6
        visible: card.searching
        spacing: 0
        RowLayout {
            Layout.fillWidth: true
            Field {
                id: field
                Layout.fillWidth: true
                placeholder: i18n("City")
                onTextChanged: wait.restart()
                onAccepted: if (card.results.length) card.choose(card.results[0])
                onCancelled: card.searching = false
                Timer { id: wait; interval: 350; onTriggered: card.find(field.text) }
            }
            IconButton { icon: "window-close-symbolic"; label: i18n("Cancel"); onClicked: card.searching = false }
        }
        PlasmaComponents.Label {
            Layout.topMargin: card.gu * 0.4
            Layout.alignment: Qt.AlignHCenter
            visible: card.note !== ""
            text: card.note
            color: Theme.glassText
            opacity: 0.7
        }
        Repeater {
            model: card.results
            Rectangle {
                id: result
                required property var modelData
                Layout.fillWidth: true
                Layout.preferredHeight: Math.round(card.gu * 1.25)
                radius: Theme.radiusItem
                color: Qt.rgba(1, 1, 1, resultArea.containsMouse ? 0.12 : 0)
                PlasmaComponents.Label {
                    anchors.fill: parent
                    anchors.leftMargin: card.gu * 0.6
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                    text: [result.modelData.name, result.modelData.admin1, result.modelData.country].filter((x) => !!x).join(", ")
                    textFormat: Text.PlainText
                    color: Theme.glassText
                }
                MouseArea { id: resultArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: card.choose(result.modelData) }
            }
        }
        Item { Layout.fillHeight: true }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: card.gu * 0.6
        visible: !card.searching && !!card.place && !!card.data_
        spacing: card.gu * 0.3

        RowLayout {
            Layout.fillWidth: true
            spacing: card.gu * 0.5
            Weather.WeatherIcon {
                Layout.preferredWidth: card.gu * 2.2
                Layout.preferredHeight: Layout.preferredWidth
                code: card.data_ ? card.data_.code : 0
                isDay: card.data_ ? card.data_.isDay : true
            }
            PlasmaComponents.Label {
                text: card.data_ ? W.deg(card.data_.temp) : ""
                color: Theme.glassText
                font.pixelSize: card.gu * 1.7
                font.weight: Font.DemiBold
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: -2
                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    text: card.place ? card.place.name : ""
                    textFormat: Text.PlainText
                    color: Theme.glassText
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }
                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    text: card.data_ ? i18n(W.label(card.data_.code, card.data_.isDay)) + " · " + W.deg(card.data_.high) + " / " + W.deg(card.data_.low) : ""
                    color: Theme.glassText
                    opacity: 0.7
                    elide: Text.ElideRight
                    font.pointSize: Kirigami.Theme.smallFont.pointSize
                }
            }
            IconButton { size: card.gu * 1.5; icon: "edit-find-symbolic"; label: i18n("Choose another city"); onClicked: card.startSearch() }
        }
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0
            Repeater {
                model: card.data_ ? W.nextHours(card.data_, card.clock.now.getTime(), 7).slice(1) : []
                ColumnLayout {
                    id: hour
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    spacing: 0
                    HourLabel {
                        // the hour there, without its minutes ("3 PM", "15:00")
                        text: {
                            const f = card.clock.timeFormat;
                            const h = W.wall(hour.modelData.time, card.data_.offset).getUTCHours();
                            return Qt.locale().toString(new Date(2000, 0, 1, h), /ap/i.test(f) ? "h AP" : f);
                        }
                        opacity: 0.6
                    }
                    Weather.WeatherIcon {
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredWidth: card.gu * 1.1
                        Layout.preferredHeight: Layout.preferredWidth
                        code: hour.modelData.code
                        isDay: hour.modelData.isDay
                    }
                    HourLabel { text: W.deg(hour.modelData.temp) }
                }
            }
        }
    }
    component HourLabel: PlasmaComponents.Label {
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignHCenter
        color: Theme.glassText
        font.pointSize: Kirigami.Theme.smallFont.pointSize
    }
}

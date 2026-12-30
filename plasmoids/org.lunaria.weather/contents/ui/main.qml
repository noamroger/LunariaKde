// Lunaria Weather: the LunariaOS weather app as a Plasma widget.
//  - on the desktop: city list, live sky with the current conditions, daily
//    and hourly forecast, sunrise and sunset
//  - in a panel: icon + temperature, the same view in a popup
// Data: Open-Meteo (free, no API key).
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami
import "weather.js" as W

PlasmoidItem {
    id: root

    // ------------------------------------------------------------ cities
    property var cities: []
    function loadCities() {
        let list = [];
        try { list = JSON.parse(Plasmoid.configuration.cities); } catch (e) {}
        cities = Array.isArray(list) ? list : [];
    }
    function saveCities(list) {
        Plasmoid.configuration.cities = JSON.stringify(list);
    }
    readonly property int current: Math.max(0, Math.min(Plasmoid.configuration.currentCity, cities.length - 1))
    readonly property var city: cities.length ? cities[current] : null
    function key(c) { return c ? c.lat.toFixed(3) + "," + c.lon.toFixed(3) : ""; }

    function select(i) { Plasmoid.configuration.currentCity = i; }
    function addCity(c) {
        const list = cities.slice();
        const k = key(c);
        let i = list.findIndex((x) => key(x) === k);
        if (i < 0) {
            list.push(c);
            i = list.length - 1;
            saveCities(list);
        }
        select(i);
    }
    function removeCity(i) {
        if (cities.length <= 1) return;
        const list = cities.slice();
        list.splice(i, 1);
        if (Plasmoid.configuration.currentCity >= i && Plasmoid.configuration.currentCity > 0) {
            Plasmoid.configuration.currentCity -= 1;
        }
        saveCities(list);
    }

    Connections {
        target: Plasmoid.configuration
        function onCitiesChanged() { root.loadCities(); root.refresh(); }
        function onFahrenheitChanged() { root.weather = ({}); root.refresh(); }
        function onForecastUrlChanged() { root.refresh(); }
    }

    // ----------------------------------------------------------- weather
    property var weather: ({})          // key -> parsed answer
    property var failed: ({})           // key -> true when the last request failed
    property int revision: 0            // bumped when weather changes
    readonly property var now_: weatherOf(city)
    function weatherOf(c) { revision; return c ? (weather[key(c)] || null) : null; }

    function fetch(c) {
        const k = key(c);
        const url = Plasmoid.configuration.forecastUrl
            + "?latitude=" + c.lat + "&longitude=" + c.lon
            + "&current=temperature_2m,apparent_temperature,weather_code,is_day"
            + "&hourly=temperature_2m,weather_code,is_day"
            + "&daily=weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset"
            + "&timezone=auto&forecast_days=10"
            + (Plasmoid.configuration.fahrenheit ? "&temperature_unit=fahrenheit" : "");
        const xhr = new XMLHttpRequest();
        xhr.onreadystatechange = function () {
            if (xhr.readyState !== XMLHttpRequest.DONE) return;
            let ok = false;
            if (xhr.status === 200) {
                try {
                    weather[k] = W.parse(JSON.parse(xhr.responseText));
                    ok = true;
                } catch (e) {
                    console.warn("Lunaria Weather: bad answer for", c.name, e);
                }
            }
            failed[k] = !ok;
            revision++;
        };
        xhr.open("GET", url);
        xhr.send();
    }
    function refresh() {
        for (const c of cities) fetch(c);
    }

    Timer {
        interval: Math.max(5, Plasmoid.configuration.refreshMinutes) * 60000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }

    // clocks and countdowns
    property double now: Date.now()
    Timer {
        interval: 20000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.now = Date.now()
    }

    Component.onCompleted: { loadCities(); refresh(); }

    // ------------------------------------------------------------ colors
    // The city list follows the color scheme, the main area follows the sky.
    // (the Plasma style is dark in both Lunaria versions, so read the
    // application palette, which follows the color scheme)
    SystemPalette { id: palette; colorGroup: SystemPalette.Active }
    readonly property bool darkScheme: {
        const c = palette.window;
        return 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b < 0.5;
    }

    // ------------------------------------------------------------ widget
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    switchWidth: Kirigami.Units.gridUnit * 16
    switchHeight: Kirigami.Units.gridUnit * 12
    toolTipMainText: city ? city.name : i18n("Weather")
    toolTipSubText: now_ ? W.deg(now_.temp) + " · " + i18n(W.label(now_.code, now_.isDay)) : ""
    Plasmoid.icon: now_ ? W.icon(now_.code, now_.isDay) : "weather-none-available"

    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: i18n("Refresh")
            icon.name: "view-refresh"
            onTriggered: root.refresh()
        }
    ]

    compactRepresentation: MouseArea {
        Layout.minimumWidth: row.implicitWidth
        Layout.preferredWidth: row.implicitWidth
        onClicked: root.expanded = !root.expanded
        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: Kirigami.Units.smallSpacing
            WeatherIcon {
                Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                Layout.preferredHeight: Layout.preferredWidth
                code: root.now_ ? root.now_.code : 3
                isDay: root.now_ ? root.now_.isDay : true
            }
            PlasmaComponents.Label {
                text: root.now_ ? W.deg(root.now_.temp) : "–"
                font.weight: Font.Medium
            }
        }
    }

    fullRepresentation: WeatherView {
        w: root
        Layout.minimumWidth: Kirigami.Units.gridUnit * 18
        Layout.minimumHeight: Kirigami.Units.gridUnit * 16
        Layout.preferredWidth: Kirigami.Units.gridUnit * 50
        Layout.preferredHeight: Kirigami.Units.gridUnit * 32
    }
}

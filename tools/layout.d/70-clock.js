// Date and time ("Sat 21 22:57"), with the calendar, the weather, a timer and
// world clocks on click. install.sh fills this in with the settings of the
// clock you had (install.d/52-clock.sh).
var savedClock = {};

if (has("org.lunaria.clock")) {
    var clock = bar.addWidget("org.lunaria.clock");
    clock.currentConfigGroup = ["General"];
    if (savedClock.weatherCities) {      // from the weather widget
        try {
            var place = JSON.parse(savedClock.weatherCities)[Number(savedClock.weatherCity) || 0];
            savedClock.weatherPlace = JSON.stringify({ name: place.name, lat: place.lat, lon: place.lon });
        } catch (e) {}
    }
    delete savedClock.weatherCities;
    delete savedClock.weatherCity;
    for (var key in savedClock) {
        var list = key === "timeZones" || key === "enabledCalendarPlugins";
        clock.writeConfig(key, list && savedClock[key] !== "" ? savedClock[key].split(",") : savedClock[key]);
    }
} else {
    clock = bar.addWidget("org.kde.plasma.digitalclock");
    clock.currentConfigGroup = ["Appearance"];
    clock.writeConfig("showDate", "true");
    clock.writeConfig("dateDisplayFormat", "BesideTime");
    clock.writeConfig("dateFormat", "custom");
    clock.writeConfig("customDateFormat", "ddd d");
    // a plain, medium-weight text like LunariaOS, not scaled to the bar
    clock.writeConfig("autoFontAndSize", "false");
    clock.writeConfig("fontSize", "11");
    clock.writeConfig("fontWeight", "500");
}

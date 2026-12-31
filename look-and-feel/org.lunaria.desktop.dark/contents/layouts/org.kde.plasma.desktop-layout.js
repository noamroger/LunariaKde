// Lunaria layout (matched to the LunariaOS videos):
// a single floating bottom taskbar in slate glass.
//  left  : launcher (half moon) | pinned and running apps
//  right : system tray (app icons) · Activity Bar pills (music, do not
//          disturb, status) · date and time · notification ring

// install.sh fills this in with your previous pinned apps (comma separated)
var savedLaunchers = "";

var known = (typeof knownWidgetTypes !== "undefined") ? knownWidgetTypes : [];
function has(id) { return known.indexOf(id) !== -1; }

// ---------- wallpaper
// The dynamic one. install.d/25-wallpapers.sh then puts back your own choice
// when Lunaria was already installed.
var allDesktops = desktops();
for (var i = 0; i < allDesktops.length; i++) {
    allDesktops[i].wallpaperPlugin = "org.lunaria.dynamic";
}

// ---------- taskbar
var bar = new Panel;
bar.location = "bottom";
bar.height = Math.round(gridUnit * 2.8);
bar.floating = true;
bar.hiding = "none";
try { bar.lengthMode = "fill"; } catch (e) {}

// keeps the first and last items centred in the bar's rounded ends,
// floating or docked
if (has("org.lunaria.edgespacer")) {
    bar.addWidget("org.lunaria.edgespacer");
}

// Index launcher (search, category pills, app grid), opened by the Meta key
// through Plasma's "Activate Application Launcher". No widget shortcut of its
// own, so Alt+Space stays with KRunner. Kickoff if the widget is missing.
var launcher;
if (has("org.lunaria.index")) {
    launcher = bar.addWidget("org.lunaria.index");
    launcher.currentConfigGroup = ["General"];
    launcher.writeConfig("icon", "lunaria-start");
} else {
    launcher = bar.addWidget("org.kde.plasma.kickoff");
    launcher.currentConfigGroup = ["General"];
    launcher.writeConfig("icon", "lunaria-start");
    launcher.writeConfig("favoritesDisplay", "0");      // icon grid
    launcher.writeConfig("applicationsDisplay", "0");   // icon grid
    launcher.writeConfig("showActionButtonCaptions", "false");
}

bar.addWidget(has("org.lunaria.separator") ? "org.lunaria.separator" : "org.kde.plasma.marginsseparator");

var tasks = bar.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("iconSpacing", "0");
tasks.writeConfig("indicateAudioStreams", "true");
tasks.writeConfig("fill", "false");
// The bar shows a blank page for an app that is not installed. Of the pins you
// had, only those that Lunaria puts there by itself can go.
var ownPins = [
    "applications:org.kde.discover.desktop",
    "preferred://filemanager",
    "applications:org.kde.konsole.desktop",
    "applications:org.kde.kcalc.desktop",
    "applications:org.kde.gwenview.desktop",
    "applications:systemsettings.desktop",
    "preferred://browser"
];
var pins = savedLaunchers !== "" ? savedLaunchers.split(",") : ownPins;
// last: on Plasma 6.3 a setting written after the pins empties them
tasks.writeConfig("launchers", pins.filter(function (pin) {
    return ownPins.indexOf(pin) === -1 || pin.indexOf("applications:") !== 0
        || applicationExists(pin.substring("applications:".length));
}).join(","));

bar.addWidget("org.kde.plasma.panelspacer");

// System tray: only app icons (Discord, Steam...). Network, bluetooth,
// volume, battery and brightness live in the status pill, music in the music
// pill and the notification ring replaces the bell. The system widgets stay
// loaded (volume keys, notification popups) but hidden.
var tray = bar.addWidget("org.kde.plasma.systemtray");
if (has("org.lunaria.activitybar")) {
    // Plasma 6.0 to 6.4 keep the tray settings in a containment of their
    // own, named by SystrayContainmentId; Plasma 6.5+ in the widget itself
    var trayConfig = tray;
    tray.currentConfigGroup = [];
    var trayId = tray.readConfig("SystrayContainmentId", 0);
    if (trayId && typeof desktopById === "function") {
        var inner = desktopById(trayId);
        if (inner) trayConfig = inner;
    }
    trayConfig.currentConfigGroup = ["General"];
    trayConfig.writeConfig("hiddenItems", ["org.kde.plasma.networkmanagement",
        "org.kde.plasma.battery", "org.kde.plasma.mediacontroller",
        "org.kde.plasma.bluetooth", "org.kde.plasma.volume",
        "org.kde.plasma.notifications", "org.kde.plasma.clipboard",
        "org.kde.plasma.devicenotifier", "org.kde.plasma.keyboardlayout",
        "org.kde.plasma.keyboardindicator", "org.kde.plasma.cameraindicator",
        "org.kde.plasma.manage-inputmethod", "org.kde.kscreen",
        "org.kde.plasma.brightness", "org.kde.plasma.printmanager"]);
    trayConfig.writeConfig("shownItems", []);
}

// "Activity Bar": music pill (cover + title) and network/battery pill
if (has("org.lunaria.activitybar")) {
    bar.addWidget("org.lunaria.activitybar");
} else if (has("plasmusic-toolbar")) {
    bar.addWidget("plasmusic-toolbar");
} else {
    bar.addWidget("org.kde.plasma.mediacontroller");
}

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

// unread notification ring and notification center
if (has("org.lunaria.notifications")) {
    bar.addWidget("org.lunaria.notifications");
}
// The ring also shows the popups: turn off Plasma's applet in the system tray.
// A new tray turns on every applet it does not know yet, hence knownItems.
if (has("org.lunaria.notifications") && has("org.lunaria.activitybar")) {
    var stock = "org.kde.plasma.notifications";
    var items = function (key) {
        var value = trayConfig.readConfig(key, "");
        return (Array.isArray(value) ? value : String(value || "").split(","))
            .filter(function (x) { return x !== "" && x !== stock; });
    };
    trayConfig.currentConfigGroup = ["General"];
    trayConfig.writeConfig("knownItems", items("knownItems").concat([stock]));
    trayConfig.writeConfig("extraItems", items("extraItems"));
}

if (has("org.lunaria.edgespacer")) {
    bar.addWidget("org.lunaria.edgespacer");
}

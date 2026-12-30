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

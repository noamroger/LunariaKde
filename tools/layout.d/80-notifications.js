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

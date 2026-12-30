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

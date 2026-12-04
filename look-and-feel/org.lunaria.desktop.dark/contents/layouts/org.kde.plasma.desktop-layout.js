// Lunaria layout (matched to the LunariaOS videos):
// a single floating bottom taskbar in slate glass.
//  left  : launcher (half moon) | pinned and running apps
//  right : Activity Bar pills (music, network/battery) · system tray · date and time

// install.sh fills this in with your previous pinned apps (comma separated)
var savedLaunchers = "";

var known = (typeof knownWidgetTypes !== "undefined") ? knownWidgetTypes : [];
function has(id) { return known.indexOf(id) !== -1; }

// ---------- wallpaper
var allDesktops = desktops();
for (var i = 0; i < allDesktops.length; i++) {
    var d = allDesktops[i];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", "file://" + userDataPath() + "/wallpapers/LunariaHaloNight");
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

bar.addWidget("org.kde.plasma.marginsseparator");

var tasks = bar.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", savedLaunchers !== "" ? savedLaunchers : [
    "applications:org.kde.discover.desktop",
    "preferred://filemanager",
    "applications:org.kde.konsole.desktop",
    "applications:org.kde.kcalc.desktop",
    "applications:org.kde.gwenview.desktop",
    "applications:systemsettings.desktop",
    "preferred://browser"
].join(","));
tasks.writeConfig("iconSpacing", "2");
tasks.writeConfig("indicateAudioStreams", "true");
tasks.writeConfig("fill", "false");

bar.addWidget("org.kde.plasma.panelspacer");

// "Activity Bar": music pill (cover + title) and network/battery pill
if (has("org.lunaria.activitybar")) {
    bar.addWidget("org.lunaria.activitybar");
} else if (has("plasmusic-toolbar")) {
    bar.addWidget("plasmusic-toolbar");
} else {
    bar.addWidget("org.kde.plasma.mediacontroller");
}

// System tray for app icons and notifications; network, battery and media
// already live in the Activity Bar pills
var tray = bar.addWidget("org.kde.plasma.systemtray");
if (has("org.lunaria.activitybar")) {
    tray.currentConfigGroup = ["General"];
    tray.writeConfig("hiddenItems", ["org.kde.plasma.networkmanagement",
        "org.kde.plasma.battery", "org.kde.plasma.mediacontroller"]);
}

var clock = bar.addWidget("org.kde.plasma.digitalclock");
clock.currentConfigGroup = ["Appearance"];
clock.writeConfig("showDate", "true");
clock.writeConfig("dateDisplayFormat", "BesideTime");
clock.writeConfig("dateFormat", "custom");
clock.writeConfig("customDateFormat", "ddd d");
clock.writeConfig("use24hFormat", "2");

if (has("org.lunaria.edgespacer")) {
    bar.addWidget("org.lunaria.edgespacer");
}

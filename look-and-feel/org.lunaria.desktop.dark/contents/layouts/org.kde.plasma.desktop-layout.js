// Disposition Lunaria (calée sur les vidéos LunariaOS) :
// une seule barre flottante en bas, en verre ardoise.
//  gauche  : lanceur (demi-lune) | applis épinglées et ouvertes
//  droite  : capsule musique (« Activity Bar ») · zone de notification · date + heure

var known = (typeof knownWidgetTypes !== "undefined") ? knownWidgetTypes : [];
function has(id) { return known.indexOf(id) !== -1; }

// ---------- fond d'écran
var allDesktops = desktops();
for (var i = 0; i < allDesktops.length; i++) {
    var d = allDesktops[i];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", "file://" + userDataPath() + "/wallpapers/LunariaHalo");
}

// ---------- barre du bas
var bar = new Panel;
bar.location = "bottom";
bar.height = Math.round(gridUnit * 2.4);
bar.floating = true;
bar.hiding = "none";
try { bar.lengthMode = "fill"; } catch (e) {}

var launcher = bar.addWidget("org.kde.plasma.kickoff");
launcher.currentConfigGroup = ["General"];
launcher.writeConfig("icon", "lunaria-start");
launcher.writeConfig("favoritesDisplay", "0");      // grille d'icônes
launcher.writeConfig("applicationsDisplay", "0");   // grille d'icônes
launcher.writeConfig("showActionButtonCaptions", "false");

bar.addWidget("org.kde.plasma.marginsseparator");

var tasks = bar.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", [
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

// « Activity Bar » : pochette + titre dans une capsule
if (has("plasmusic-toolbar")) {
    bar.addWidget("plasmusic-toolbar");
} else {
    bar.addWidget("org.kde.plasma.mediacontroller");
}

bar.addWidget("org.kde.plasma.systemtray");

var clock = bar.addWidget("org.kde.plasma.digitalclock");
clock.currentConfigGroup = ["Appearance"];
clock.writeConfig("showDate", "true");
clock.writeConfig("dateDisplayFormat", "BesideTime");
clock.writeConfig("dateFormat", "custom");
clock.writeConfig("customDateFormat", "ddd d");
clock.writeConfig("use24hFormat", "2");

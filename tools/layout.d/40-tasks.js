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
tasks.writeConfig("iconSpacing", "0");
tasks.writeConfig("indicateAudioStreams", "true");
tasks.writeConfig("fill", "false");

bar.addWidget("org.kde.plasma.panelspacer");

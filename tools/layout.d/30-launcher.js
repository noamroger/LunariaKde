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

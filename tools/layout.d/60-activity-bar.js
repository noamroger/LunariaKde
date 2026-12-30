// "Activity Bar": music pill (cover + title) and network/battery pill
if (has("org.lunaria.activitybar")) {
    bar.addWidget("org.lunaria.activitybar");
} else if (has("plasmusic-toolbar")) {
    bar.addWidget("plasmusic-toolbar");
} else {
    bar.addWidget("org.kde.plasma.mediacontroller");
}

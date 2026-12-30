var clock = bar.addWidget("org.kde.plasma.digitalclock");
clock.currentConfigGroup = ["Appearance"];
clock.writeConfig("showDate", "true");
clock.writeConfig("dateDisplayFormat", "BesideTime");
clock.writeConfig("dateFormat", "custom");
clock.writeConfig("customDateFormat", "ddd d");
clock.writeConfig("use24hFormat", "2");
// a plain, medium-weight "Sat 21 22:57" like LunariaOS, not scaled to the bar
clock.writeConfig("autoFontAndSize", "false");
clock.writeConfig("fontSize", "11");
clock.writeConfig("fontWeight", "500");

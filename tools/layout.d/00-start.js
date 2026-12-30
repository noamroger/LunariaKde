// Lunaria layout (matched to the LunariaOS videos):
// a single floating bottom taskbar in slate glass.
//  left  : launcher (half moon) | pinned and running apps
//  right : system tray (app icons) · Activity Bar pills (music, do not
//          disturb, status) · date and time · notification ring

// install.sh fills this in with your previous pinned apps (comma separated)
var savedLaunchers = "";

var known = (typeof knownWidgetTypes !== "undefined") ? knownWidgetTypes : [];
function has(id) { return known.indexOf(id) !== -1; }

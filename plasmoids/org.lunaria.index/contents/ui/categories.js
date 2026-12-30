// LunariaOS categories, made from the menus of the distribution.
// A menu is known by its icon: its name is translated, its icon is not.
.pragma library

// IndexView.qml translates these names when it shows them
const order = [QT_TR_NOOP("Productivity"), QT_TR_NOOP("Developing"), QT_TR_NOOP("Multimedia"),
               QT_TR_NOOP("Games"), QT_TR_NOOP("Social"), QT_TR_NOOP("Internet"),
               QT_TR_NOOP("Education"), QT_TR_NOOP("System"), QT_TR_NOOP("Other")];

const menus = [
    [/development/, "Developing"],
    [/office|utilities|accessories/, "Productivity"],
    [/graphics|multimedia/, "Multimedia"],
    [/games|toys/, "Games"],
    [/internet|network/, "Internet"],
    [/education|science/, "Education"],
    [/system|help|preferences/, "System"]
];

// Menus have no "social" part: these apps leave Internet for it
const social = /discord|vesktop|telegram|signal|element|whatsapp|slack|teams|zoom|skype|mumble|teamspeak|neochat|fractal|nheko|konversation|kopete|pidgin|dino|gajim|hexchat|polari|quassel|tokodon|tuba|mastodon|thunderbird|kmail|geary|evolution|betterbird|messenger|jami|wire|revolt|caprine|ferdium|session-desktop/i;

function ofMenu(icon) {
    for (const [pattern, name] of menus) {
        if (pattern.test(icon)) {
            return name;
        }
    }
    return "Other";
}

function ofApp(menuIcon, id) {
    const name = ofMenu(menuIcon);
    return name === "Internet" && social.test(id) ? "Social" : name;
}

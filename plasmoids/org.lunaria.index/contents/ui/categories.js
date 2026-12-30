// LunariaOS categories, made from the menus of the distribution.
// A menu is known by its icon: its name is translated, its icon is not.
.pragma library

const order = ["Productivity", "Developing", "Multimedia", "Games", "Social",
               "Internet", "Education", "System", "Other"];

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

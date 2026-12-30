import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: page
    required property var look
    required property var settings
    readonly property var now: settings.state
    readonly property string latest: settings.latestVersion
    readonly property bool fromDev: String(now.version).indexOf("dev") === 0
    spacing: Kirigami.Units.gridUnit

    Card {
        look: page.look
        title: i18n("Version")
        SettingRow {
            look: page.look
            title: page.fromDev ? i18n("Lunaria, development version") : i18n("Lunaria %1", page.now.version)
            note: settings.running === "latest" ? i18n("Asking GitHub…")
                : page.latest === "?" ? i18n("GitHub did not answer. Try again later.")
                : page.latest !== "" && !page.fromDev ? (page.latest === page.now.version ? i18n("This is the last version.") : i18n("Version %1 is available.", page.latest))
                : i18n("An update opens a terminal, asks for your password, and keeps all your choices.")
            Row {
                spacing: Kirigami.Units.largeSpacing
                PillButton { look: page.look; visible: !page.fromDev; enabled: !settings.busy; text: i18n("Check"); onClicked: settings.checkUpdate() }
                PillButton {
                    look: page.look
                    primary: true
                    visible: page.fromDev || (page.latest !== "" && page.latest !== "?" && page.latest !== page.now.version)
                    text: i18n("Update")
                    onClicked: settings.terminal("update")
                }
            }
        }
    }
    Card {
        look: page.look
        title: i18n("Parts of the theme")
        Repeater {
            model: [
                { key: "GTK_THEME_FILES", title: i18n("GTK apps"), note: i18n("The look of the GNOME and GTK apps") },
                { key: "GTK_FLATPAK", title: i18n("Flatpak apps"), note: i18n("They may read the GTK theme") },
                { key: "FIREFOX_THEME", title: i18n("Firefox"), note: i18n("An update of Firefox can break part of it") },
                { key: "LUNARIA_ICONS", title: i18n("Lunaria icons"), note: i18n("Off: WhiteSur or Papirus") },
                { key: "NOTIF_POPUPS", title: i18n("Notifications and volume pill"), note: i18n("Off: Plasma's own") },
                { key: "APP_LAYOUTS", title: i18n("Simpler toolbars"), note: i18n("In Dolphin, Kate, Konsole and other KDE apps") },
                { key: "SDDM", title: i18n("Update the login screen"), note: i18n("Off: it is left as it is") },
                { key: "UNION", title: i18n("Union app style"), note: i18n("Experimental, for Plasma 6.8 and newer") },
                { key: "RESET_LAYOUT", title: i18n("Set the bar up again"), note: i18n("Off: an update never touches your panels, and does not add what is new in them") }
            ]
            SettingRow {
                required property var modelData
                look: page.look
                title: modelData.title
                note: modelData.note
                Switch {
                    look: page.look
                    label: modelData.title
                    checked: page.now.parts[modelData.key] === true
                    onToggled: on => settings.setPart(modelData.key, on)
                }
            }
        }
        SettingRow {
            look: page.look
            title: settings.partsChanged ? i18n("Apply these choices now") : i18n("Install again")
            note: i18n("Runs the installation in a terminal. The next update keeps these choices too.")
            PillButton { look: page.look; primary: settings.partsChanged; text: i18n("Apply"); onClicked: settings.terminal("apply") }
        }
    }
}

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
    // 1 when the version a is newer than b, as "1.10.0" is newer than "1.9.2"
    function newer(a, b) {
        const x = String(a).split(".").map(Number), y = String(b).split(".").map(Number);
        for (let i = 0; i < 3; i++) if ((x[i] || 0) !== (y[i] || 0)) return (x[i] || 0) > (y[i] || 0);
        return false;
    }
    readonly property bool canUpdate: fromDev || (latest !== "" && latest !== "?" && newer(latest, now.version))
    readonly property var job: settings.job
    spacing: Kirigami.Units.gridUnit

    Card {
        look: page.look
        visible: page.job.state !== ""
        title: page.job.job === "update" ? i18n("Update") : i18n("Installation")
        SettingRow {
            look: page.look
            title: page.job.state === "running" ? i18n("In progress…")
                : page.job.state === "ok" ? i18n("Lunaria %1 is installed", page.job.version)
                : page.job.job === "update" ? i18n("The update did not finish") : i18n("The installation did not finish")
            note: page.job.state === "running" ? i18n("Follow it in the terminal window, which may ask for your password. You can go on using your computer.")
                : page.job.state === "ok" ? i18n("Your choices were kept. Log out and back in to see everything.")
                : page.job.job === "update" ? i18n("Lunaria %1 is still installed, with your settings. The terminal says what went wrong: often, the Internet connection.", page.job.version)
                : i18n("The terminal says what went wrong. Try again to finish it: your settings are kept.")
            Row {
                visible: page.job.state !== "running"
                spacing: Kirigami.Units.largeSpacing
                PillButton { look: page.look; visible: page.job.state === "failed"; primary: true; text: i18n("Try again"); onClicked: settings.terminal(page.job.job) }
                PillButton { look: page.look; text: i18n("Close"); onClicked: settings.dismissJob() }
            }
        }
    }
    Card {
        look: page.look
        title: i18n("Version")
        SettingRow {
            look: page.look
            title: page.fromDev ? i18n("Lunaria, development version") : i18n("Lunaria %1", page.now.version)
            note: settings.running === "latest" ? i18n("Asking GitHub…")
                : page.latest === "?" ? i18n("GitHub did not answer. Try again later.")
                : page.latest !== "" && !page.fromDev ? (page.canUpdate ? i18n("Version %1 is available. Your choices are kept.", page.latest) : i18n("This is the last version."))
                : i18n("An update opens a terminal, asks for your password, and keeps all your choices.")
            Row {
                spacing: Kirigami.Units.largeSpacing
                PillButton { look: page.look; visible: !page.fromDev; enabled: !settings.busy; text: i18n("Check"); onClicked: settings.checkUpdate() }
                PillButton {
                    look: page.look
                    primary: true
                    visible: page.canUpdate
                    enabled: !settings.busy && !settings.working
                    text: i18nc("@action:button", "Update")
                    onClicked: settings.terminal("update")
                }
            }
        }
        SettingRow {
            look: page.look
            visible: !page.fromDev
            title: i18n("Look for updates every day")
            note: i18n("A notification offers the new version. Nothing is installed without you.")
            Switch {
                look: page.look
                label: i18n("Look for updates every day")
                checked: page.now.updateCheck === true
                onToggled: on => settings.set("update-check", on, "updateCheck")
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
                { key: "RESET_LAYOUT", title: i18n("Set the bar up again"), note: i18n("Off: an update never touches your panels, and does not add what is new in them") }
            ].concat(page.now.union ? [{ key: "UNION", title: i18n("Union app style"), note: i18n("Experimental. Off: Kvantum") }] : [])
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
            PillButton { look: page.look; primary: settings.partsChanged; enabled: !settings.busy && !settings.working; text: i18n("Apply"); onClicked: settings.terminal("apply") }
        }
    }
}

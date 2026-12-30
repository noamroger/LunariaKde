import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCMUtils

ColumnLayout {
    id: page
    required property var look
    required property var settings
    readonly property var now: settings.state
    spacing: Kirigami.Units.gridUnit

    Card {
        look: page.look
        title: i18n("Animations")
        SettingRow {
            look: page.look
            title: i18n("Movement")
            note: i18n("Reduced: windows, menus and widgets fade, nothing slides or grows")
            Segments {
                look: page.look
                label: i18n("Movement")
                value: page.now.motion
                options: [{ value: "full", text: i18n("Full") }, { value: "reduced", text: i18n("Reduced") }]
                onPicked: value => settings.set("motion", value, "motion")
            }
        }
        SettingRow {
            look: page.look
            title: i18n("Speed")
            note: i18n("Set for the whole desktop in System Settings")
            PillButton { look: page.look; text: i18n("Open"); onClicked: KCMUtils.KCMLauncher.openSystemSettings("kcm_animations") }
        }
    }
    Card {
        look: page.look
        title: i18n("Windows")
        SettingRow {
            look: page.look
            title: i18n("Lunaria Alt+Tab")
            note: i18n("Off: KDE's own window switcher. Another one can be chosen in System Settings.")
            Switch { look: page.look; label: i18n("Lunaria Alt+Tab"); checked: page.now.switcher; onToggled: on => settings.set("switcher", on, "switcher") }
        }
        SettingRow {
            look: page.look
            title: i18n("Desktop name")
            note: i18n("A pill names the virtual desktop when you change to another one")
            Switch { look: page.look; label: i18n("Desktop name"); checked: page.now.desktopPill; onToggled: on => settings.set("desktop-pill", on, "desktopPill") }
        }
    }
    Card {
        look: page.look
        title: i18n("Keyboard")
        SettingRow {
            look: page.look
            title: i18n("Do not disturb")
            note: i18n("Meta+N turns it on and off. To change the keys, look for “Do Not Disturb (Lunaria)”.")
            PillButton { look: page.look; text: i18n("Shortcuts"); onClicked: KCMUtils.KCMLauncher.openSystemSettings("kcm_keys") }
        }
    }
}

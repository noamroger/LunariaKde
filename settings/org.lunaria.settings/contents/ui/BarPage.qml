import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "place.js" as Place

ColumnLayout {
    id: page
    required property var look
    required property var settings
    readonly property var now: settings.state
    readonly property var live: now.live
    readonly property bool own: String(now.logo).charAt(0) === "/"
    spacing: Kirigami.Units.gridUnit

    Text {
        visible: page.live.bar !== true
        Layout.fillWidth: true
        wrapMode: Text.WordWrap
        color: page.look.muted
        text: i18n("The Lunaria bar is not on this desktop, so some of these settings have no effect.")
    }
    Card {
        look: page.look
        title: i18n("Launcher")
        SettingRow {
            look: page.look
            wide: true
            title: i18n("Logo")
            Flow {
                width: parent.width
                spacing: Kirigami.Units.largeSpacing * 1.5
                Repeater {
                    model: [{ value: "sparkle", text: i18n("Sparkle") }, { value: "orbit", text: i18n("Orbit") }, { value: "crescent", text: i18n("Crescent") },
                            { value: "halo", text: i18n("Halo") }, { value: "classic", text: i18n("Classic") }]
                    Tile {
                        required property var modelData
                        look: page.look
                        implicitWidth: 74
                        pictureHeight: 60
                        fill: "#0E1923"
                        text: modelData.text
                        checked: page.now.logo === modelData.value
                        onClicked: settings.set("logo", modelData.value, "logo")
                        Image {
                            anchors.centerIn: parent
                            sourceSize: Qt.size(30, 30)
                            source: "file://" + Place.home + "/icons/logos/" + modelData.value + ".svg"
                        }
                    }
                }
                Tile {
                    visible: page.now.picker || page.own
                    look: page.look
                    implicitWidth: 74
                    pictureHeight: 60
                    fill: page.own ? "#0E1923" : page.look.groove
                    text: i18n("Your own")
                    checked: page.own
                    onClicked: settings.pick("logo", i18n("Launcher logo"))
                    Image { visible: page.own; anchors.centerIn: parent; width: 30; height: 30; fillMode: Image.PreserveAspectFit; cache: false; source: page.own ? "file://" + page.now.logo : "" }
                    Kirigami.Icon { visible: !page.own; anchors.centerIn: parent; width: 20; height: 20; source: "list-add-symbolic"; color: page.look.text; isMask: true }
                }
            }
        }
    }
    Card {
        look: page.look
        title: i18n("Behaviour")
        enabled: page.live.bar === true
        SettingRow {
            look: page.look
            title: i18n("Floating bar")
            note: i18n("Leaves a gap with the edges of the screen when no window touches it")
            Switch { look: page.look; label: i18n("Floating bar"); checked: page.live.floating === true; onToggled: on => settings.setLive("bar-floating", on, "floating") }
        }
        SettingRow {
            look: page.look
            title: i18n("Make room for windows")
            note: i18n("The bar hides when a window covers it, and comes back when you touch the edge")
            Switch { look: page.look; label: i18n("Make room for windows"); checked: page.live.hide === true; onToggled: on => settings.setLive("bar-hide", on, "hide") }
        }
    }
    Card {
        look: page.look
        title: i18n("Status pill")
        enabled: page.live.bar === true
        SettingRow {
            look: page.look
            title: i18n("Background apps")
            note: i18n("Their icons join the pill, and Plasma's own tray is hidden")
            Switch { look: page.look; label: i18n("Background apps"); checked: page.live.appIcons === true; onToggled: on => settings.setLive("app-icons", on, "appIcons") }
        }
        SettingRow {
            look: page.look
            title: i18n("Phone")
            note: i18n("A pill with its battery when it connects through KDE Connect")
            Switch { look: page.look; label: i18n("Phone"); checked: page.live.phonePill === true; onToggled: on => settings.setLive("phone-pill", on, "phonePill") }
        }
    }
}

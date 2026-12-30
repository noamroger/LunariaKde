import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "place.js" as Place

ColumnLayout {
    id: page
    required property var look
    required property var settings
    readonly property var now: settings.state
    spacing: Kirigami.Units.gridUnit

    Card {
        look: page.look
        title: i18n("Lock screen")
        SettingRow {
            look: page.look
            wide: true
            title: i18n("Clock")
            note: page.now.lockClock === false ? i18n("Plasma 6.0 keeps its own lock screen: this clock is only for the login screen of Lunaria. Plasma 6.1 and newer show it on both.") : ""
            Grid {
                columns: 3
                columnSpacing: Kirigami.Units.largeSpacing * 2
                rowSpacing: Kirigami.Units.largeSpacing * 1.5
                Repeater {
                    model: [{ value: "bold", text: i18n("Bold") }, { value: "classic", text: i18n("Classic") }, { value: "inverted", text: i18n("Inverted") },
                            { value: "stacked", text: i18n("Stacked") }, { value: "text", text: i18n("Text") }, { value: "one", text: i18n("One") }]
                    Tile {
                        required property var modelData
                        look: page.look
                        implicitWidth: 156
                        pictureHeight: 96
                        text: modelData.text
                        checked: page.now.clock === modelData.value
                        onClicked: settings.set("clock", modelData.value, "clock")
                        Kirigami.ShadowedImage {
                            anchors.fill: parent
                            radius: 12
                            color: "transparent"   // white over the picture on Plasma 6.0 without a GPU
                            fillMode: Image.PreserveAspectCrop
                            sourceSize.width: 400
                            source: "file://" + Place.home + "/wallpapers/LunariaArcNight/contents/images/3840x2160.png"
                        }
                        Loader {   // the real clock of the lock screen
                            anchors.centerIn: parent
                            Component.onCompleted: setSource("file://" + Place.home + "/lockscreen/Clock.qml",
                                { style: modelData.value, size: { bold: 28, stacked: 27, text: 26 }[modelData.value] || 38 })
                        }
                    }
                }
            }
        }
    }
    Card {
        look: page.look
        title: i18n("Login screen")
        visible: page.now.login !== "none"
        SettingRow {
            look: page.look
            title: page.now.login === "same" ? i18n("Same clock and accent as here") : i18n("The login screen still has the previous look")
            note: i18n("It belongs to the whole computer: changing it asks for your password.")
            PillButton {
                look: page.look
                visible: page.now.login !== "same"
                enabled: !settings.busy
                text: i18n("Use the same look")
                onClicked: settings.login()
            }
        }
    }
}

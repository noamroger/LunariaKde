import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "accents.js" as Accents
import "place.js" as Place

ColumnLayout {
    id: page
    required property var look
    required property var settings
    readonly property var now: settings.state
    readonly property var accentNames: ({ blue: i18n("Blue"), violet: i18n("Violet"), pink: i18n("Pink"), red: i18n("Red"),
        orange: i18n("Orange"), green: i18n("Green"), teal: i18n("Teal"), graphite: i18n("Graphite") })
    readonly property bool custom: String(now.accent).charAt(0) === "#"
    readonly property bool adjusted: custom && String(now.accentHex).toUpperCase() !== String(now.accent).toUpperCase()
    spacing: Kirigami.Units.gridUnit

    Card {
        look: page.look
        title: i18n("Colours")
        SettingRow {
            look: page.look
            wide: true
            title: i18n("Mode")
            Flow {
                width: parent.width
                spacing: Kirigami.Units.gridUnit
                Repeater {
                    model: [{ value: "light", text: i18n("Light") }, { value: "dark", text: i18n("Dark") }]
                        .concat(page.now.hasAuto ? [{ value: "auto", text: i18n("Automatic") }] : [])
                    Tile {
                        required property var modelData
                        look: page.look
                        implicitWidth: 142
                        pictureHeight: 88
                        fill: "transparent"
                        text: modelData.text
                        checked: page.now.mode === modelData.value
                        onClicked: settings.set("mode", modelData.value, "mode")
                        MiniDesktop { anchors.fill: parent; dark: modelData.value === "dark"; accent: page.look.accent }
                        // automatic: the right half is the dark one
                        Item {
                            visible: modelData.value === "auto"
                            anchors { right: parent.right; top: parent.top; bottom: parent.bottom }
                            width: parent.width / 2
                            clip: true
                            MiniDesktop { anchors.right: parent.right; width: parent.width * 2; height: parent.height; dark: true; accent: page.look.accent }
                        }
                    }
                }
            }
        }
        SettingRow {
            look: page.look
            wide: true
            title: i18n("Accent")
            note: i18n("Buttons, selections and sliders, in the bar, the KDE and GTK apps and the lock screen. Open apps may need to be started again.")
                + (page.adjusted ? " " + i18n("Your colour is made a little darker or lighter where needed, so that words and symbols stay easy to read.") : "")
            Flow {
                width: parent.width
                spacing: 12
                Repeater {
                    model: Accents.accents
                    Rectangle {
                        id: dot
                        required property var modelData
                        readonly property bool checked: page.now.accent === modelData.name
                        width: 34
                        height: 34
                        radius: 17
                        color: modelData.color
                        activeFocusOnTab: true
                        function choose() { settings.set("accent", modelData.name, "accent"); }
                        Accessible.role: Accessible.RadioButton
                        Accessible.name: page.accentNames[modelData.name]
                        Accessible.checked: checked
                        Accessible.onPressAction: choose()
                        Keys.onSpacePressed: choose()
                        Keys.onReturnPressed: choose()
                        FocusRing { look: page.look; target: dot }
                        Rectangle { visible: dot.checked; anchors.centerIn: parent; width: 12; height: 12; radius: 6; color: "#FFFFFF" }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: dot.choose() }
                    }
                }
                Rectangle {
                    id: own
                    visible: page.now.picker || page.custom
                    width: word.implicitWidth + (page.custom ? 46 : 28)
                    height: 34
                    radius: 17
                    color: page.look.groove
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Button
                    Accessible.name: word.text
                    Accessible.onPressAction: settings.pick("accent", i18n("Accent colour"))
                    Keys.onSpacePressed: settings.pick("accent", i18n("Accent colour"))
                    Keys.onReturnPressed: settings.pick("accent", i18n("Accent colour"))
                    FocusRing { look: page.look; target: own }
                    Rectangle { visible: page.custom; x: 8; anchors.verticalCenter: parent.verticalCenter; width: 18; height: 18; radius: 9; color: page.custom ? page.now.accent : "transparent"; border.width: 1; border.color: page.look.edge }
                    Text {
                        id: word
                        anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                        text: page.custom ? page.now.accent : i18n("Other…")
                        color: page.look.text
                        font.pointSize: Kirigami.Theme.defaultFont.pointSize
                    }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: settings.pick("accent", i18n("Accent colour")) }
                }
            }
        }
    }

    Card {
        look: page.look
        title: i18n("Surfaces")
        SettingRow {
            look: page.look
            title: i18n("Transparency")
            note: i18n("Of the bar, its popups and the windows")
            Segments {
                look: page.look
                label: i18n("Transparency")
                value: page.now.glass
                options: [{ value: "clear", text: i18n("More") }, { value: "standard", text: i18n("Standard") }, { value: "solid", text: i18n("None") }]
                onPicked: value => settings.set("glass", value, "glass")
            }
        }
        SettingRow {
            look: page.look
            title: i18n("Density")
            note: page.now.kvantum ? i18n("Height of the bar, and of the buttons and lists in the KDE apps") : i18n("Height of the bar")
            Segments {
                look: page.look
                label: i18n("Density")
                value: page.now.density
                options: [{ value: "compact", text: i18n("Compact") }, { value: "standard", text: i18n("Standard") }, { value: "roomy", text: i18n("Roomy") }]
                onPicked: value => settings.set("density", value, "density")
            }
        }
    }

    Card {
        look: page.look
        title: i18n("Wallpaper")
        SettingRow {
            look: page.look
            wide: true
            title: i18n("Dynamic wallpaper")
            note: page.now.live.wallpaper === "" ? i18n("You use a picture of your own. Choose one of these to replace it.")
                                                 : i18n("Changes with the sun, and with the light or dark mode")
            Flow {
                width: parent.width
                spacing: Kirigami.Units.largeSpacing * 1.5
                Repeater {
                    model: ["Arc", "Dunes", "Silk", "Halo", "Clouds"]
                    Tile {
                        required property string modelData
                        look: page.look
                        implicitWidth: 100
                        pictureHeight: 60
                        text: i18n(modelData)
                        checked: page.now.live.wallpaper === modelData
                        onClicked: settings.setLive("wallpaper", modelData, "wallpaper")
                        Kirigami.ShadowedImage {
                            anchors.fill: parent
                            radius: 12
                            color: "transparent"   // white over the picture on Plasma 6.0 without a GPU
                            fillMode: Image.PreserveAspectCrop
                            sourceSize.width: 300
                            source: "file://" + Place.home + "/wallpapers/Lunaria" + modelData + (page.look.dark ? "Evening" : "") + "/contents/images/3840x2160.jpg"
                        }
                    }
                }
            }
        }
        SettingRow {
            look: page.look
            title: i18n("Rounded screen corners")
            note: i18n("Drawn by the dynamic wallpaper")
            Switch {
                look: page.look
                label: i18n("Rounded screen corners")
                enabled: !!page.now.live.wallpaper
                checked: page.now.live.corners === true
                onToggled: on => settings.setLive("corners", on, "corners")
            }
        }
    }
}

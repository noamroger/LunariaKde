import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "sun.js" as Sun
import "place.js" as Place
import "sets.js" as Sets

ColumnLayout {
    id: root

    // given by Plasma
    property var configDialog
    property var wallpaperConfiguration

    property string cfg_Set
    property string cfg_Moment
    property string cfg_Version
    property alias cfg_FixedHours: hours.checked
    property int cfg_Sunrise
    property int cfg_Sunset
    property alias cfg_RoundCorners: corners.checked
    property alias cfg_CornerRadius: radius.value
    property alias formLayout: form

    readonly property var sun: Place.latitude > 90 ? null : Sun.times(new Date(), Place.latitude, Place.longitude)
    readonly property bool dark: cfg_Version === "auto" ? palette.window.hslLightness < 0.5 : cfg_Version === "dark"

    function clock(minutes) {
        return new Date(2000, 0, 1, 0, Math.round(minutes)).toLocaleTimeString(Qt.locale(), Locale.ShortFormat);
    }

    SystemPalette { id: palette }

    component Choice: QQC2.ComboBox {
        property string current
        signal picked(string value)
        textRole: "text"
        valueRole: "value"
        currentIndex: model.findIndex(m => m.value === current)
        onActivated: picked(currentValue)
    }
    component TimeBox: QQC2.SpinBox {
        from: 0; to: 1435; stepSize: 15
        editable: true
        textFromValue: v => String(Math.floor(v / 60)).padStart(2, "0") + ":" + String(v % 60).padStart(2, "0")
        valueFromText: t => { const p = t.split(":"); return (Number(p[0]) || 0) * 60 + (Number(p[1]) || 0); }
    }

    Kirigami.FormLayout {
        id: form
        Layout.fillWidth: true

        Choice {
            Kirigami.FormData.label: i18nd("lunaria", "Picture:")
            model: [{ value: "auto", text: i18nd("lunaria", "Follows the sun") }, { value: "day", text: i18nd("lunaria", "Always day") },
                    { value: "evening", text: i18nd("lunaria", "Always evening") }, { value: "night", text: i18nd("lunaria", "Always night") }]
            current: root.cfg_Moment
            onPicked: value => root.cfg_Moment = value
        }
        QQC2.Label {
            visible: root.cfg_Moment === "auto" && !hours.checked && root.sun !== null
            opacity: 0.7
            text: !root.sun ? "" : root.sun.always === "day" ? i18nd("lunaria", "The sun does not set today")
                : root.sun.always === "night" ? i18nd("lunaria", "The sun does not rise today")
                : i18nd("lunaria", "%1: sunrise at %2, sunset at %3", Place.name, root.clock(root.sun.sunrise), root.clock(root.sun.sunset))
        }
        QQC2.CheckBox {
            id: hours
            visible: root.cfg_Moment === "auto"
            text: i18nd("lunaria", "Choose the hours")
        }
        RowLayout {
            visible: root.cfg_Moment === "auto" && hours.checked
            QQC2.Label { text: i18nd("lunaria", "Sunrise") }
            TimeBox { value: root.cfg_Sunrise; onValueModified: root.cfg_Sunrise = value }
            QQC2.Label { text: i18nd("lunaria", "Sunset") }
            TimeBox { value: root.cfg_Sunset; onValueModified: root.cfg_Sunset = value }
        }
        Choice {
            Kirigami.FormData.label: i18nd("lunaria", "Version:")
            model: [{ value: "auto", text: i18nd("lunaria", "Same as the color scheme") }, { value: "light", text: i18ndc("lunaria", "version of the wallpaper", "Light") },
                    { value: "dark", text: i18ndc("lunaria", "version of the wallpaper", "Dark") }]
            current: root.cfg_Version
            onPicked: value => root.cfg_Version = value
        }
        RowLayout {
            Kirigami.FormData.label: i18nd("lunaria", "Screen:")
            QQC2.CheckBox { id: corners; text: i18nd("lunaria", "Rounded corners") }
            QQC2.Slider {
                id: radius
                enabled: corners.checked
                from: 8; to: 40; stepSize: 2
                Layout.preferredWidth: Kirigami.Units.gridUnit * 8
            }
        }
    }

    // one card per set: its day, evening and night side by side
    GridView {
        id: grid
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumHeight: cellHeight
        clip: true
        readonly property int columns: Math.max(1, Math.floor(width / (Kirigami.Units.gridUnit * 14)))
        cellWidth: Math.floor(width / columns)
        cellHeight: Math.round((cellWidth - 16) * 9 / 16) + Kirigami.Units.gridUnit * 2 + 16
        model: Sets.names
        delegate: QQC2.AbstractButton {
            id: card
            required property string modelData
            readonly property bool chosen: root.cfg_Set === modelData
            width: grid.cellWidth
            height: grid.cellHeight
            padding: 8
            text: i18nd("lunaria", modelData)
            checkable: false
            Accessible.role: Accessible.RadioButton
            Accessible.checked: chosen
            onClicked: root.cfg_Set = modelData
            contentItem: ColumnLayout {
                spacing: 4
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Row {
                        anchors.fill: parent
                        anchors.margins: 4
                        Repeater {
                            model: ["day", "evening", "night"]
                            Item {
                                id: strip
                                required property int index
                                required property string modelData
                                width: parent.width / 3
                                height: parent.height
                                clip: true
                                Image {
                                    x: -strip.index * strip.width
                                    width: strip.width * 3
                                    height: strip.height
                                    asynchronous: true
                                    fillMode: Image.PreserveAspectCrop
                                    sourceSize: Qt.size(640, 360)
                                    source: Qt.resolvedUrl(Sets.picture(card.modelData, strip.modelData, root.dark))
                                }
                            }
                        }
                    }
                    Rectangle {
                        anchors.fill: parent
                        color: "transparent"
                        radius: 12
                        border.width: card.chosen ? 3 : card.hovered || card.visualFocus ? 2 : 0
                        border.color: card.chosen ? Kirigami.Theme.highlightColor : Qt.alpha(Kirigami.Theme.textColor, 0.35)
                    }
                }
                QQC2.Label {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: card.text
                    font.bold: card.chosen
                }
            }
        }
    }
}

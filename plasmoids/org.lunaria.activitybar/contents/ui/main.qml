// Lunaria Activity Bar: the pills on the right of the LunariaOS taskbar.
//  - music pill (cover + title) when something is playing; click: glass player
//  - "Do not disturb" pill while notifications are silenced; click: turn off
//  - status pill (network, bluetooth, volume, battery); click: status card
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.private.mpris as Mpris
import org.kde.kirigami as Kirigami
import "lunaria"

PlasmoidItem {
    id: root

    // ---------------------------------------------------------------- music
    Mpris.Mpris2Model { id: mpris }
    readonly property var player: mpris.currentPlayer
    readonly property bool hasPlayer: !!player && (player.track || "") !== ""
    readonly property string track: player ? (player.track || "") : ""
    readonly property string artist: player ? (player.artist || "") : ""
    readonly property string artUrl: player ? (player.artUrl || "") : ""
    readonly property bool playing: !!player && player.playbackStatus === Mpris.PlaybackStatus.Playing

    // Players often give the cover as a data: URL, so the colours are read
    // from a loaded Image rather than from the URL itself.
    Image {
        id: coverImage
        source: root.artUrl
        visible: false
        asynchronous: true
        sourceSize: Qt.size(96, 96)
        onStatusChanged: if (status === Image.Ready) albumColors.update()
    }
    Kirigami.ImageColors {
        id: albumColors
        source: coverImage
    }
    // album colour, or the Lunaria blue without a cover
    readonly property color albumColor: artUrl !== "" && albumColors.dominant.a > 0
        ? albumColors.dominant : Theme.accent

    // --------------------------------------------------------------- status
    P5Support.DataSource {
        id: power
        engine: "powermanagement"
        connectedSources: ["Battery", "AC Adapter"]
    }
    readonly property bool hasBattery: !!power.data["Battery"] && power.data["Battery"]["Has Battery"] === true
    readonly property int batteryPercent: hasBattery ? power.data["Battery"]["Percent"] : 0
    readonly property bool charging: !!power.data["AC Adapter"] && power.data["AC Adapter"]["Plugged in"] === true

    Loader {
        id: network
        source: "NetworkSource.qml"
    }
    readonly property string networkIcon: network.item ? network.item.iconName : "network-wireless-symbolic"
    readonly property string networkLabel: network.item ? network.item.label : ""

    Loader { id: volume; source: "VolumeSource.qml" }
    Loader { id: bluetooth; source: "BluetoothSource.qml" }
    Loader { id: dnd; source: "DndSource.qml" }
    readonly property bool dndActive: !!dnd.item && dnd.item.active

    function batteryIcon() {
        if (!hasBattery) return "battery-missing-symbolic";
        const level = Math.min(100, Math.round(batteryPercent / 10) * 10);
        const pad = level < 100 ? ("00" + level).slice(-3) : "100";
        return "battery-" + pad + (charging ? "-charging" : "") + "-symbolic";
    }

    // ---------------------------------------------------------------- popup
    property string page: "status"
    function open(which) {
        if (expanded && page === which) {
            expanded = false;
        } else {
            page = which;
            expanded = true;
        }
    }

    preferredRepresentation: compactRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    toolTipMainText: hasPlayer ? track : i18n("Status")
    toolTipSubText: hasPlayer ? artist : networkLabel

    compactRepresentation: Item {
        id: compact
        // LunariaOS pills are about half the bar's height
        readonly property real pillHeight: Math.round(Math.max(Kirigami.Units.gridUnit * 1.3, Math.min(height * 0.64, Kirigami.Units.gridUnit * 1.7)))
        readonly property real iconSize: Math.round(pillHeight * 0.58)
        readonly property real fontSize: Math.max(Kirigami.Theme.smallFont.pointSize, Kirigami.Theme.defaultFont.pointSize * 0.95)
        // a little air between the last pill and the clock
        Layout.minimumWidth: pills.implicitWidth + Kirigami.Units.smallSpacing * 2
        Layout.preferredWidth: Layout.minimumWidth

        component BarIcon: Kirigami.Icon {
            anchors.verticalCenter: parent ? parent.verticalCenter : undefined
            width: compact.iconSize; height: width
            color: "white"
            isMask: true
        }
        component BarLabel: PlasmaComponents.Label {
            anchors.verticalCenter: parent ? parent.verticalCenter : undefined
            color: "white"
            font.weight: Font.Medium
            font.pointSize: compact.fontSize
        }

        RowLayout {
            id: pills
            anchors.verticalCenter: parent.verticalCenter
            spacing: Kirigami.Units.smallSpacing * 2

            Pill {
                id: musicPill
                visible: root.hasPlayer
                Layout.preferredHeight: compact.pillHeight
                Layout.preferredWidth: implicitWidth
                tint: root.albumColor
                active: root.expanded && root.page === "music"
                onClicked: root.open("music")

                Rectangle {
                    width: compact.pillHeight * 0.7; height: width
                    radius: width * 0.3
                    anchors.verticalCenter: parent.verticalCenter
                    color: Qt.rgba(1, 1, 1, 0.15)
                    clip: true
                    Image {
                        anchors.fill: parent
                        source: root.artUrl
                        fillMode: Image.PreserveAspectCrop
                        visible: root.artUrl !== ""
                    }
                    Kirigami.Icon {
                        anchors.fill: parent; anchors.margins: 2
                        visible: root.artUrl === ""
                        source: "media-playback-start-symbolic"
                        color: "white"
                    }
                }
                BarLabel {
                    text: root.track
                    elide: Text.ElideRight
                    width: Math.min(implicitWidth, Kirigami.Units.gridUnit * 9)
                }
            }

            Pill {
                id: dndPill
                visible: root.dndActive
                Layout.preferredHeight: compact.pillHeight
                Layout.preferredWidth: implicitWidth
                onClicked: if (dnd.item) dnd.item.toggle()
                // a white "no entry" disc, as in LunariaOS
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: compact.iconSize * 0.9; height: width; radius: width / 2
                    color: "white"
                    Rectangle {
                        anchors.centerIn: parent
                        width: parent.width * 0.55; height: Math.max(2, Math.round(parent.width * 0.16))
                        radius: height / 2
                        color: Theme.glass
                    }
                }
                BarLabel { text: i18n("Do not disturb") }
            }

            // the timer pill comes from the clock widget
            Loader {
                id: timerPill
                source: "../../../org.lunaria.clock/contents/ui/timer/BarTimer.qml"
                visible: status === Loader.Ready && item.active
                Layout.preferredHeight: compact.pillHeight
                Layout.preferredWidth: item ? item.implicitWidth : 0
            }

            Pill {
                id: statusPill
                Layout.preferredHeight: compact.pillHeight
                Layout.preferredWidth: implicitWidth
                active: root.expanded && root.page === "status"
                onClicked: root.open("status")

                BarIcon { source: root.networkIcon }
                BarIcon {
                    visible: !!bluetooth.item && bluetooth.item.available
                    source: bluetooth.item ? bluetooth.item.iconName : ""
                }
                BarIcon {
                    visible: !!volume.item && volume.item.available
                    source: volume.item ? volume.item.iconName : ""
                }
                BarIcon {
                    visible: root.hasBattery
                    source: root.batteryIcon()
                }
                BarLabel {
                    visible: root.hasBattery
                    text: root.batteryPercent + "%"
                }
            }
        }
    }

    fullRepresentation: Item {
        id: full
        Layout.preferredWidth: Kirigami.Units.gridUnit * 21
        Layout.preferredHeight: Kirigami.Units.gridUnit * 12.5
        Layout.minimumWidth: Layout.preferredWidth
        Layout.minimumHeight: Layout.preferredHeight

        PlayerCard {
            anchors.fill: parent
            visible: root.page === "music"
            shown: root.expanded && root.page === "music"
            player: root.player
            track: root.track
            artist: root.artist
            artUrl: root.artUrl
            playing: root.playing
            accent: root.albumColor
        }
        StatusCard {
            anchors.fill: parent
            visible: root.page === "status"
            shown: root.expanded && root.page === "status"
            networkIcon: root.networkIcon
            networkLabel: root.networkLabel
            hasBattery: root.hasBattery
            batteryIcon: root.batteryIcon()
            batteryPercent: root.batteryPercent
            charging: root.charging
        }
    }
}

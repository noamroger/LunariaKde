// Lunaria Activity Bar: the pills on the right of the LunariaOS taskbar.
//  - music pill (cover + title) when something is playing; click: glass player
//  - status pill (network + battery); click: quick status card
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.private.mpris as Mpris
import org.kde.kirigami as Kirigami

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
        ? albumColors.dominant : "#2F7BF5"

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
        readonly property real pillHeight: Math.round(Math.max(height * 0.92, Kirigami.Units.gridUnit * 1.75))
        Layout.minimumWidth: pills.implicitWidth
        Layout.preferredWidth: pills.implicitWidth

        RowLayout {
            id: pills
            anchors.verticalCenter: parent.verticalCenter
            spacing: Kirigami.Units.smallSpacing * 3

            Pill {
                id: musicPill
                visible: root.hasPlayer
                Layout.preferredHeight: compact.pillHeight
                Layout.preferredWidth: implicitWidth
                tint: root.albumColor
                active: root.expanded && root.page === "music"
                onClicked: root.open("music")

                Rectangle {
                    width: compact.pillHeight * 0.62; height: width
                    radius: width * 0.28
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
                        anchors.fill: parent; anchors.margins: 3
                        visible: root.artUrl === ""
                        source: "media-playback-start-symbolic"
                        color: "white"
                    }
                }
                PlasmaComponents.Label {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.track
                    color: "white"
                    font.weight: Font.Medium
                    font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.25
                    elide: Text.ElideRight
                    width: Math.min(implicitWidth, Kirigami.Units.gridUnit * 9)
                }
            }

            Pill {
                id: statusPill
                Layout.preferredHeight: compact.pillHeight
                Layout.preferredWidth: implicitWidth
                active: root.expanded && root.page === "status"
                onClicked: root.open("status")

                Kirigami.Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Kirigami.Units.iconSizes.smallMedium; height: width
                    source: root.networkIcon
                    color: "white"
                    isMask: true
                }
                Kirigami.Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: root.hasBattery
                    width: Kirigami.Units.iconSizes.smallMedium; height: width
                    source: root.batteryIcon()
                    color: "white"
                    isMask: true
                }
                PlasmaComponents.Label {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: root.hasBattery
                    text: root.batteryPercent + "%"
                    color: "white"
                    font.weight: Font.Medium
                    font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.25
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

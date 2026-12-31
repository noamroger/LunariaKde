// Lunaria Activity Bar: the pills on the right of the LunariaOS taskbar.
//  - music pill (cover + title) when something is playing; click: glass player
//  - "Do not disturb" pill while notifications are silenced; click: turn off
//  - phone pill while a phone is connected (KDE Connect)
//  - status pill (background apps, network, bluetooth, volume, battery);
//    click: control center, wheel: volume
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

    readonly property string batteryState: {
        if (!hasBattery) return "";
        const battery = power.data["Battery"];
        const state = battery["State"];
        if (state === "FullyCharged" || (charging && batteryPercent >= 100)) return i18n("Fully charged");
        const minutes = Math.round((battery["Smoothed Remaining msec"] || battery["Remaining msec"] || 0) / 60000);
        const time = minutes < 1 ? "" : minutes < 60 ? i18n("%1 min", minutes)
            : i18n("%1 h %2", Math.floor(minutes / 60), ("0" + minutes % 60).slice(-2));
        if (state === "Charging") return time ? i18n("Full in %1", time) : i18n("Charging");
        if (charging) return i18n("Plugged in, not charging");
        return time ? i18n("%1 left", time) : i18n("On battery");
    }

    // Each part of the system comes from a library that may be missing: the
    // Loader then has no item and what depends on it is hidden.
    Loader { id: networkLoader; source: "NetworkSource.qml" }
    Loader { id: volumeLoader; source: "VolumeSource.qml" }
    Loader { id: bluetoothLoader; source: "BluetoothSource.qml" }
    Loader { id: dndLoader; source: "DndSource.qml" }
    Loader { id: phoneLoader; source: "PhoneSource.qml" }
    Loader { id: brightnessLoader; source: "BrightnessSource.qml" }
    Loader { id: powerLoader; source: "PowerSource.qml" }
    Loader { id: clipboardLoader; source: "ClipboardSource.qml" }
    Loader { source: "UpdateSource.qml"; onLoaded: item.run = root.run }
    Loader { id: trayLoader }        // last: it asks which parts loaded
    readonly property var network: networkLoader.item
    readonly property var volume: volumeLoader.item
    readonly property var bluetooth: bluetoothLoader.item
    readonly property var dnd: dndLoader.item
    readonly property var phones: phoneLoader.item
    readonly property var brightness: brightnessLoader.item
    readonly property var power: powerLoader.item
    readonly property var clipboard: clipboardLoader.item
    // without it, Plasma's own tray simply stays in the bar
    readonly property var tray: trayLoader.item
    readonly property string networkIcon: network ? network.iconName : "network-wireless-symbolic"
    readonly property string networkLabel: network ? network.label : ""
    readonly property bool dndActive: !!dnd && dnd.active

    // ------------------------------------------------------ dark mode, commands
    P5Support.DataSource {
        id: shell
        engine: "executable"
        property var callbacks: ({})
        onNewData: (command, data) => {
            const done = callbacks[command];
            delete callbacks[command];
            disconnectSource(command);
            if (done) done(data["stdout"].trim());
        }
    }
    function run(command, done) {
        if (done) shell.callbacks[command] = done;
        shell.connectSource(command);
    }
    property bool darkMode: false
    function readAppearance() {
        run("kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage", name => darkMode = /dark$/.test(name));
    }
    function setDarkMode(on) {
        darkMode = on;
        run("plasma-apply-lookandfeel -a org.lunaria.desktop" + (on ? ".dark" : ""), readAppearance);
    }
    Component.onCompleted: {
        readAppearance();
        trayLoader.setSource("TraySource.qml", {
            containment: Qt.binding(() => Plasmoid.containment),
            enabled: Qt.binding(() => Plasmoid.configuration.appIcons),
            replaced: replacedWidgets()
        });
    }
    // Plasma's own tray widgets that this one does the job of. When a library
    // is missing or too old, Plasma's icon stays reachable instead.
    function replacedWidgets() {
        const ids = ["org.kde.plasma.mediacontroller", "org.kde.plasma.notifications"];
        if (network) ids.push("org.kde.plasma.networkmanagement");
        if (bluetooth) ids.push("org.kde.plasma.bluetooth");
        if (volume) ids.push("org.kde.plasma.volume");
        if (phones) ids.push("org.kde.kdeconnect");
        if (clipboard) ids.push("org.kde.plasma.clipboard");
        if (brightness) ids.push("org.kde.plasma.brightness");
        if (brightness && power) ids.push("org.kde.plasma.battery");   // one widget before Plasma 6.2
        return ids;
    }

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

        OwnHighlight { expanded: root.expanded }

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
                tint: Theme.negative
                Layout.preferredHeight: compact.pillHeight
                Layout.preferredWidth: implicitWidth
                onClicked: if (root.dnd) root.dnd.toggle()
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

            // The phone says its name when it connects, then keeps to its
            // battery level.
            Pill {
                id: phonePill
                readonly property var phone: root.phones ? root.phones.first : null
                property bool news: false
                visible: !!phone && Plasmoid.configuration.phonePill
                Layout.preferredHeight: compact.pillHeight
                Layout.preferredWidth: implicitWidth
                onVisibleChanged: if (visible) { news = true; newsTimer.restart(); }
                onClicked: root.open("status")
                // not while the card is open: it would move with the pill
                Timer { id: newsTimer; interval: 8000; onTriggered: if (!root.expanded) phonePill.news = false; else restart() }

                BarIcon { source: "smartphone-symbolic" }
                BarLabel {
                    visible: text !== ""
                    text: !phonePill.phone ? "" : phonePill.news ? i18n("Connected to %1", phonePill.phone.name)
                        : phonePill.phone.charge >= 0 ? i18n("%1%", phonePill.phone.charge) : ""
                    elide: Text.ElideRight
                    width: Math.min(implicitWidth, Kirigami.Units.gridUnit * 13)
                }
            }

            // Timer of the Lunaria clock (org.lunaria.clock), which owns it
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
                onScrolled: direction => { if (root.volume) root.volume.step(direction); }

                Repeater {
                    model: root.tray ? root.tray.visibleApps : null
                    delegate: TrayIcon {
                        tray: root.tray.tray
                        apps: root.tray.visibleApps
                        anchors.verticalCenter: parent ? parent.verticalCenter : undefined
                        width: compact.iconSize * 1.15; height: compact.pillHeight
                        iconSize: Math.round(compact.iconSize * 1.15)
                    }
                }
                BarIcon {
                    // unknown network: only there so that the pill is never empty
                    visible: !!root.network || !(root.hasBattery || (root.volume && root.volume.available))
                    source: root.networkIcon
                }
                BarIcon {
                    visible: !!root.bluetooth && root.bluetooth.available
                    source: root.bluetooth ? root.bluetooth.iconName : ""
                }
                BarIcon {
                    visible: !!root.volume && root.volume.available
                    source: root.volume ? root.volume.iconName : ""
                }
                BarIcon {
                    visible: root.hasBattery
                    source: root.batteryIcon()
                }
                BarLabel {
                    visible: root.hasBattery
                    text: i18n("%1%", root.batteryPercent)
                }
            }
        }
    }

    fullRepresentation: Item {
        id: full
        Layout.preferredWidth: Kirigami.Units.gridUnit * 21
        Layout.preferredHeight: root.page === "music" ? Kirigami.Units.gridUnit * 12.5 : center.wantedHeight
        Layout.minimumWidth: Layout.preferredWidth
        Layout.minimumHeight: Layout.preferredHeight
        Layout.maximumHeight: Layout.preferredHeight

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
        ControlCenter {
            id: center
            anchors.fill: parent
            visible: root.page === "status"
            shown: root.expanded && root.page === "status"
            bar: root
        }
    }
}

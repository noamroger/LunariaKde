// Control center: switches, sliders, phone, background apps and battery, with
// a page for what needs more room (networks, devices, power, clipboard).
// Every part depends on the hardware and hides when there is none.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCMUtils
import org.kde.plasma.components as PlasmaComponents
import "lunaria"

GlassCard {
    id: card
    required property var bar        // main.qml: the state of the system
    tint: Theme.glass
    tintStrength: 0.35

    readonly property var network: bar.network
    readonly property var bluetooth: bar.bluetooth
    readonly property var volume: bar.volume
    property bool noClipboard: false
    readonly property var brightness: brightnessLoader.item
    readonly property var power: powerLoader.item
    readonly property var night: nightLoader.item
    readonly property var phones: bar.phones
    Loader { id: brightnessLoader; source: "BrightnessSource.qml" }
    Loader { id: powerLoader; source: "PowerSource.qml" }
    Loader { id: nightLoader; source: "NightLightSource.qml" }

    readonly property real margin: Kirigami.Units.smallSpacing
    implicitHeight: Math.ceil(home.implicitHeight + 2 * margin)
    // the pages scroll, but they need some room even on a simple machine
    readonly property real wantedHeight: page === "" ? implicitHeight
        : Math.max(implicitHeight, Kirigami.Units.gridUnit * 21)

    property string page: ""
    function go(name) { page = name; }
    onShownChanged: if (shown) { page = ""; bar.readAppearance(); home.forceActiveFocus(); }

    ColumnLayout {
        id: home
        anchors.fill: parent
        anchors.margins: card.margin
        spacing: Kirigami.Units.smallSpacing * 2
        visible: opacity > 0
        opacity: card.page === "" ? 1 : 0
        transform: Translate { x: (1 - home.opacity) * -Kirigami.Units.gridUnit * 1.5 }
        Behavior on opacity { NumberAnimation { duration: Theme.durationHover; easing.type: Easing.OutCubic } }

        GridLayout {
            id: tiles
            // with an odd number of tiles, the last one takes the whole row
            readonly property var shownTiles: [networkTile, bluetoothTile, dndTile, darkTile, nightTile, powerTile].filter(t => t.visible)
            readonly property var wideTile: shownTiles.length % 2 ? shownTiles[shownTiles.length - 1] : null
            Layout.fillWidth: true
            columns: 2
            uniformCellWidths: true
            columnSpacing: Kirigami.Units.smallSpacing * 2
            rowSpacing: columnSpacing

            ToggleTile {
                id: networkTile
                Layout.columnSpan: tiles.wideTile === networkTile ? 2 : 1
                visible: !!card.network
                readonly property bool wifi: !!card.network && card.network.wifiAvailable
                icon: wifi && !card.network.wifiOn ? "network-wireless-off" : card.bar.networkIcon
                title: wifi ? i18n("Wi-Fi") : i18n("Network")
                detail: !card.network ? "" : wifi && !card.network.wifiOn ? i18n("Off")
                    : wifi && card.network.wifiName !== "" ? card.network.wifiName
                    : card.network.connected ? i18n("Connected") : i18n("Not connected")
                on: wifi ? card.network.wifiOn : !!card.network && card.network.connected
                hasPage: true
                onToggled: { if (wifi) card.network.setWifi(!on); else card.go("network"); }
                onOpened: card.go("network")
            }
            ToggleTile {
                id: bluetoothTile
                Layout.columnSpan: tiles.wideTile === bluetoothTile ? 2 : 1
                visible: !!card.bluetooth && card.bluetooth.available
                icon: card.bluetooth ? card.bluetooth.iconName : ""
                title: i18n("Bluetooth")
                detail: !card.bluetooth ? "" : !card.bluetooth.on ? i18n("Off")
                    : card.bluetooth.connected ? card.bluetooth.deviceNames : i18n("On")
                on: !!card.bluetooth && card.bluetooth.on
                hasPage: true
                onToggled: card.bluetooth.setOn(!on)
                onOpened: card.go("bluetooth")
            }
            ToggleTile {
                id: dndTile
                Layout.columnSpan: tiles.wideTile === dndTile ? 2 : 1
                visible: !!card.bar.dnd
                icon: on ? "notifications-disabled-symbolic" : "notifications-symbolic"
                title: i18n("Do not disturb")
                detail: on ? i18n("On") : i18n("Off")
                on: card.bar.dndActive
                onToggled: card.bar.dnd.toggle()
            }
            ToggleTile {
                id: darkTile
                Layout.columnSpan: tiles.wideTile === darkTile ? 2 : 1
                icon: "weather-clear-night-symbolic"
                title: i18n("Dark mode")
                detail: on ? i18n("On") : i18n("Off")
                on: card.bar.darkMode
                onToggled: card.bar.setDarkMode(!on)
            }
            ToggleTile {
                id: nightTile
                Layout.columnSpan: tiles.wideTile === nightTile ? 2 : 1
                visible: !!card.night && card.night.available
                icon: "redshift-status-on-symbolic"
                title: i18n("Night light")
                detail: card.night ? card.night.detail : ""
                on: !!card.night && card.night.on
                onToggled: card.bar.run(card.night.command + (on ? "false" : "true"))
            }
            ToggleTile {
                id: powerTile
                Layout.columnSpan: tiles.wideTile === powerTile ? 2 : 1
                visible: !!card.power
                // a computer without power profiles still has "keep awake"
                readonly property bool profiles: !!card.power && card.power.available
                icon: profiles ? card.power.icon(card.power.profile) : "system-suspend-inhibited-symbolic"
                title: profiles ? i18n("Power mode") : i18n("Keep awake")
                detail: profiles ? card.power.title(card.power.profile) : on ? i18n("On") : i18n("Off")
                on: !!card.power && (profiles ? card.power.profile !== "balanced" : card.power.awake)
                hasPage: profiles
                onToggled: { if (profiles) card.power.nextProfile(); else card.power.setAwake(!on); }
                onOpened: card.go("power")
            }
        }

        Rectangle {
            Layout.fillWidth: true
            // from the data: "visible" of a child is false while a page covers the card
            visible: (!!card.volume && card.volume.available) || (!!card.brightness && card.brightness.available)
            implicitHeight: sliders.implicitHeight + Kirigami.Units.smallSpacing * 3
            radius: Theme.radiusCard
            color: Qt.rgba(1, 1, 1, 0.06)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.07)
            ColumnLayout {
                id: sliders
                anchors.left: parent.left; anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: Kirigami.Units.smallSpacing * 1.5
                anchors.rightMargin: Kirigami.Units.smallSpacing
                spacing: Kirigami.Units.smallSpacing
                SliderRow {
                    id: volumeRow
                    Layout.fillWidth: true
                    visible: !!card.volume && card.volume.available
                    icon: card.volume ? card.volume.iconName : ""
                    iconLabel: dimmed ? i18n("Unmute") : i18n("Mute")
                    label: i18n("Volume")
                    value: card.volume ? card.volume.level : 0
                    dimmed: !!card.volume && card.volume.muted
                    hasPage: true
                    onMoved: v => card.volume.setLevel(card.volume.sink, v)
                    onIconClicked: card.volume.toggleMute()
                    onOpened: card.go("sound")
                }
                SliderRow {
                    id: brightnessRow
                    Layout.fillWidth: true
                    visible: !!card.brightness && card.brightness.available
                    icon: "brightness-high-symbolic"
                    iconActive: false
                    label: i18n("Brightness")
                    value: card.brightness ? card.brightness.level : 0
                    hasPage: true
                    onMoved: v => card.brightness.setLevel(card.brightness.main, v)
                    onOpened: card.go("displays")
                }
            }
        }

        Repeater {
            model: card.phones ? card.phones.devices.model : null
            delegate: PhoneCard {
                required property int index
                Layout.fillWidth: true
                phone: card.phones.devices.objectAt(index)
                onUsed: card.bar.expanded = false
            }
        }

        ListRow {
            id: appsRow
            Layout.fillWidth: true
            readonly property var tray: card.bar.tray
            visible: tray.available && appIcons.count > 0
            clickable: false
            title: i18n("Background apps")
            Repeater {
                id: appIcons
                model: appsRow.tray.allApps
                delegate: TrayIcon {
                    tray: appsRow.tray.tray
                    apps: appsRow.tray.allApps
                    Layout.preferredWidth: Math.round(Kirigami.Units.gridUnit * 1.7)
                    Layout.preferredHeight: Layout.preferredWidth
                    iconSize: Kirigami.Units.iconSizes.smallMedium
                    onOpened: card.bar.expanded = false
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing * 1.5
            TextButton {
                visible: card.bar.hasBattery
                icon: card.bar.batteryIcon()
                text: card.bar.batteryPercent + "%"
                onClicked: card.go("power")
            }
            PlasmaComponents.Label {
                Layout.fillWidth: true
                text: card.bar.hasBattery ? card.bar.batteryState : ""
                color: Qt.rgba(1, 1, 1, 0.68)
                font: Kirigami.Theme.smallFont
                elide: Text.ElideRight
            }
            IconButton {
                icon: "edit-paste-symbolic"
                label: i18n("Clipboard")
                visible: !card.noClipboard
                onClicked: card.go("clipboard")
            }
            IconButton {
                icon: "configure-symbolic"
                label: i18n("System settings")
                onClicked: {
                    KCMUtils.KCMLauncher.openSystemSettings("");
                    card.bar.expanded = false;
                }
            }
        }
    }

    // a page is only loaded while it is open
    Loader {
        id: pages
        anchors.fill: parent
        anchors.margins: card.margin
        active: card.page !== ""
        opacity: status === Loader.Ready ? 1 : 0
        transform: Translate { x: (1 - pages.opacity) * Kirigami.Units.gridUnit * 1.5 }
        Behavior on opacity { NumberAnimation { duration: Theme.durationResize; easing.type: Easing.OutCubic } }
        function load() {
            const files = {
                network: ["NetworkPage.qml", { network: card.network }],
                bluetooth: ["BluetoothPage.qml", { bluetooth: card.bluetooth }],
                sound: ["SoundPage.qml", { volume: card.volume }],
                displays: ["DisplaysPage.qml", { brightness: card.brightness }],
                power: ["PowerPage.qml", { power: card.power, battery: card.bar }],
                clipboard: ["ClipboardPage.qml", {}]
            };
            if (files[card.page]) setSource(files[card.page][0], files[card.page][1]);
            else source = "";
        }
        // a library is missing (Plasma 6.0 has no clipboard module)
        onStatusChanged: {
            if (status !== Loader.Error) return;
            if (card.page === "clipboard") card.noClipboard = true;
            card.page = "";
        }
        focus: true
    }
    onPageChanged: pages.load()
    Connections {
        target: pages.item
        ignoreUnknownSignals: true
        function onBack() { card.page = ""; home.forceActiveFocus(); }
        function onCloseRequested() { card.bar.expanded = false; }
        function onPairRequested() { card.bar.run("bluedevil-wizard"); }
    }
}

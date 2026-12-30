// Networks: join, leave, type a password, airplane mode.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.networkmanagement as PlasmaNM
import "lunaria"

Page {
    id: page
    required property var network
    title: network.wifiAvailable ? i18n("Wi-Fi") : i18n("Network")
    kcm: "kcm_networkmanagement"
    switchable: network.wifiAvailable
    on: network.wifiOn
    onToggled: network.setWifi(!network.wifiOn)

    property string asking: ""       // network whose password is being typed
    property string error: ""

    Component.onCompleted: if (network.wifiOn) network.handler.requestScan()
    Timer {
        interval: 10200; repeat: true
        running: page.network.wifiOn && page.asking === ""
        onTriggered: page.network.handler.requestScan()
    }
    Connections {
        target: page.network.handler
        function onConnectionActivationFailed(path, message) { page.error = message; }
    }

    PlasmaNM.NetworkModel { id: networks }
    PlasmaNM.AppletProxyModel { id: sorted; sourceModel: networks }

    ListRow {
        Layout.fillWidth: true
        visible: page.error !== ""
        icon: "dialog-warning-symbolic"
        title: i18n("Could not connect")
        detail: page.error
        onClicked: page.error = ""
    }
    CardList {
        id: list
        model: sorted
        visible: count > 0
        delegate: ListRow {
            id: row
            required property var model
            required property int index
            readonly property bool active: model.ConnectionState === PlasmaNM.Enums.Activated
            readonly property bool busy: model.ConnectionState === PlasmaNM.Enums.Activating
                                      || model.ConnectionState === PlasmaNM.Enums.Deactivating
            readonly property bool known: !!model.Uuid
            readonly property bool wireless: model.Type === PlasmaNM.Enums.Wireless
            readonly property bool open: model.SecurityType <= PlasmaNM.Enums.NoneSecurity
                                      || model.SecurityType === PlasmaNM.Enums.OWE
            readonly property bool needsPassword: !known && wireless
                && [PlasmaNM.Enums.StaticWep, PlasmaNM.Enums.WpaPsk, PlasmaNM.Enums.Wpa2Psk, PlasmaNM.Enums.SAE].indexOf(model.SecurityType) >= 0
            readonly property string key: model.ItemUniqueName + model.SpecificPath
            readonly property bool asking: page.asking === key

            width: ListView.view.width
            icon: String(model.ConnectionIcon).replace(/(-symbolic)?$/, "-symbolic")
            title: model.ItemUniqueName
            detail: active ? i18n("Connected") : busy ? (model.DeviceState || i18n("Connecting…"))
                : known ? i18n("Saved") : wireless ? (open ? i18n("Open network") : i18n("Secured")) : ""
            selected: active
            clickable: !active && !asking
            onClicked: {
                page.error = "";
                if (busy) page.network.handler.deactivateConnection(model.ConnectionPath, model.DevicePath);
                else if (known) page.network.handler.activateConnection(model.ConnectionPath, model.DevicePath, model.SpecificPath);
                else if (needsPassword) ask(true);
                else {
                    // for a company network, KDE opens its own window to fill in
                    page.network.handler.addAndActivateConnection(model.DevicePath, model.SpecificPath);
                    if (wireless && !open) page.closeRequested();
                }
            }
            // the list must not move while a password is typed
            function ask(on) {
                sorted.setData(sorted.index(index, 0), on, PlasmaNM.NetworkModel.DelayModelUpdatesRole);
                page.asking = on ? key : "";
            }
            // once the list has measured the taller row
            onHeightChanged: if (asking) Qt.callLater(() => { if (row.ListView.view) row.ListView.view.positionViewAtIndex(row.index, ListView.Contain); })
            Component.onDestruction: if (asking) page.asking = ""

            PlasmaComponents.BusyIndicator {
                visible: row.busy
                Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                Layout.preferredHeight: Layout.preferredWidth
            }
            TextButton {
                visible: row.active
                text: i18n("Disconnect")
                onClicked: page.network.handler.deactivateConnection(row.model.ConnectionPath, row.model.DevicePath)
            }
            below: Loader {
                Layout.fillWidth: true
                active: row.asking
                visible: active
                sourceComponent: PasswordRow {
                    wep: row.model.SecurityType === PlasmaNM.Enums.StaticWep
                    onAccepted: password => {
                        const device = row.model.DevicePath, point = row.model.SpecificPath;
                        row.ask(false);
                        page.network.handler.addAndActivateConnection(device, point, password);
                    }
                    onCancelled: row.ask(false)
                }
            }
        }
    }
    EmptyNote {
        visible: list.count === 0
        icon: "network-wireless-off-symbolic"
        text: page.network.airplane ? i18n("Airplane mode is on")
            : page.network.wifiAvailable && !page.network.wifiOn ? i18n("Wi-Fi is off")
            : page.network.wifiAvailable ? i18n("Looking for networks…") : i18n("No network found")
    }
    ListRow {
        Layout.fillWidth: true
        visible: page.network.wifiAvailable
        clickable: false
        icon: "network-flightmode-on-symbolic"
        title: i18n("Airplane mode")
        GlassSwitch {
            label: i18n("Airplane mode")
            checked: page.network.airplane
            onToggled: page.network.setAirplane(!page.network.airplane)
        }
    }
}

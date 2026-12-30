// The icons of the background apps (Discord, Steam...). They come from
// Plasma's system tray widget, which stays in the bar but is hidden: it also
// carries Plasma's own background widgets (volume keys, device popups).
import QtQuick
import org.kde.kitemmodels as KItemModels
import org.kde.plasma.core as PlasmaCore

Item {
    id: source
    property var containment        // the bar
    property bool enabled: true
    property var widget: null       // the system tray widget
    // Plasma 6.0 to 6.4 keep the tray in a containment inside the widget
    readonly property var tray: !widget ? null
        : widget.systemTrayModel ? widget
        : widget.internalSystray ? widget.internalSystray.plasmoid : null
    readonly property bool available: enabled && !!tray
    readonly property alias visibleApps: visibleApps    // shown in the bar
    readonly property alias allApps: allApps            // shown in the card

    // Plasma's own widgets that the bar already replaces
    readonly property var replaced: ["org.kde.plasma.networkmanagement", "org.kde.plasma.battery",
        "org.kde.plasma.bluetooth", "org.kde.plasma.volume", "org.kde.plasma.brightness",
        "org.kde.plasma.mediacontroller", "org.kde.plasma.notifications", "org.kde.plasma.clipboard",
        "org.kde.kdeconnect"]

    function find() {
        const applets = containment ? containment.applets : [];
        for (let i = 0; i < applets.length; ++i) {
            if (applets[i].pluginName === "org.kde.plasma.systemtray") {
                widget = applets[i];
                return;
            }
        }
        widget = null;
    }
    // Hidden widgets take no room in the bar and come back in edit mode
    function hide() {
        if (widget && tray && widget.status !== PlasmaCore.Types.HiddenStatus) {
            widget.status = PlasmaCore.Types.HiddenStatus;
        }
    }
    function show() {
        if (widget && widget.status === PlasmaCore.Types.HiddenStatus) {
            widget.status = PlasmaCore.Types.ActiveStatus;
        }
    }
    function sync() { if (enabled) hide(); else show(); }

    onContainmentChanged: find()
    onWidgetChanged: Qt.callLater(sync)
    onTrayChanged: Qt.callLater(sync)
    onEnabledChanged: sync()
    Component.onCompleted: find()
    Component.onDestruction: show()
    Connections {
        target: source.containment
        function onAppletsChanged() { Qt.callLater(source.find); }
    }
    Connections {   // the tray gives itself the status of its busiest icon
        target: source.widget
        ignoreUnknownSignals: true
        function onStatusChanged() { if (source.enabled) Qt.callLater(source.hide); }
        function onInternalSystrayChanged() { Qt.callLater(source.sync); }
    }

    component Apps: KItemModels.KSortFilterProxyModel {
        property bool everything: false
        sourceModel: source.available ? source.tray.systemTrayModel : null
        filterRowCallback: (row, parent) => {
            const read = name => sourceModel.data(sourceModel.index(row, 0, parent), sourceModel.KItemModels.KRoleNames.role(name));
            const status = read("effectiveStatus");
            if (status !== PlasmaCore.Types.ActiveStatus && !everything) return false;
            if (read("itemType") !== "Plasmoid") return status !== PlasmaCore.Types.HiddenStatus;
            return status === PlasmaCore.Types.ActiveStatus && read("hasApplet") && source.replaced.indexOf(read("itemId")) < 0;
        }
    }
    Apps { id: visibleApps }
    Apps { id: allApps; everything: true }
}

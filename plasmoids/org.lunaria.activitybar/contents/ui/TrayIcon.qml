// The icon of a background app: click opens it, right click opens its menu.
import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import "lunaria"

MouseArea {
    id: icon
    required property var model
    required property int index
    readonly property int row: index
    property var apps               // the model of this icon
    property var tray
    property real iconSize: height
    readonly property bool plasmoid: model.itemType === "Plasmoid"
    readonly property bool attention: model.status === PlasmaCore.Types.NeedsAttentionStatus
    readonly property string name: plasmoid ? (model.applet ? model.applet.plasmoid.title : "")
        : (model.Title || model.ToolTipTitle || model.name || model.display || model.Id || "")
    // an app was opened: the card can close
    signal opened()

    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: name
    Accessible.onPressAction: open(width / 2, height / 2)
    Keys.onReturnPressed: open(width / 2, height / 2)
    Keys.onSpacePressed: open(width / 2, height / 2)
    Keys.onMenuPressed: menu(width / 2, height / 2)

    // Plasma 6.0 to 6.4: a service object for each icon
    function call(operation, x, y) {
        const o = model.Service.operationDescription(operation);
        const at = tray.popupPosition(icon, x, y);
        o.x = at.x;
        o.y = at.y;
        return model.Service.startOperationCall(o);
    }
    // Plasma 6.8: Flatpak apps running without a window
    function openBackgroundApp() {
        let index = apps.index(row, 0);
        while (index.valid && index.model.mapToSource) index = index.model.mapToSource(index);
        index.model.openBackgroundApp(index);
    }
    function open(x, y) {
        if (plasmoid) model.applet.expanded = !model.applet.expanded;
        else if (model.itemType === "BackgroundApp") openBackgroundApp();
        else if (model.ItemIsMenu) return menu(x, y);
        else if (tray.activate) tray.activate(model.DataEngineSource, tray.popupPosition(icon, x, y), icon);
        else call("Activate", x, y).finished.connect(job => { if (!job.result) menu(x, y); });
        opened();
    }
    function menu(x, y) {
        if (plasmoid) tray.showPlasmoidMenu(model.applet, 0, 0);
        else if (model.itemType === "BackgroundApp") return;
        else if (tray.openContextMenu) tray.openContextMenu(model.DataEngineSource, tray.popupPosition(icon, x, y), icon);
        else {
            const job = call("ContextMenu", x, y);
            job.finished.connect(() => tray.showStatusNotifierContextMenu(job, icon));
        }
    }
    onClicked: mouse => {
        if (mouse.button === Qt.RightButton) menu(mouse.x, mouse.y);
        else if (mouse.button === Qt.LeftButton) open(mouse.x, mouse.y);
        else if (tray.secondaryActivate && model.itemType === "StatusNotifier")
            tray.secondaryActivate(model.DataEngineSource, tray.popupPosition(icon, mouse.x, mouse.y));
    }
    onWheel: wheel => {
        if (tray.scroll && model.itemType === "StatusNotifier" && wheel.angleDelta.y !== 0)
            tray.scroll(model.DataEngineSource, wheel.angleDelta.y, "vertical");
    }

    Kirigami.Icon {
        anchors.centerIn: parent
        width: icon.iconSize; height: width
        source: icon.plasmoid ? (icon.model.applet ? icon.model.applet.plasmoid.icon : "")
            : (icon.attention && (icon.model.AttentionIcon || icon.model.AttentionIconName))
              || icon.model.Icon || icon.model.IconName || icon.model.icon || icon.model.decoration || "application-x-executable"
        color: "white"          // recolours the monochrome icons only
        scale: icon.pressed ? 0.84 : icon.containsMouse || icon.activeFocus ? 1.12 : 1
        Behavior on scale { NumberAnimation { duration: Theme.durationPress; easing.type: Easing.OutCubic } }
    }
}

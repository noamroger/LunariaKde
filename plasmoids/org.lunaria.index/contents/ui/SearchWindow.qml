// Index Search: the launcher in a window centered on the screen, opened by
// the widget's global shortcut. It starts as a small search box and grows into
// the full app grid with "View all apps".
import QtQuick
import QtQuick.Window
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

PlasmaCore.Dialog {
    id: win

    property var appsModel
    property var plasmoidItem

    location: PlasmaCore.Types.Floating
    type: PlasmaCore.Dialog.Normal
    flags: Qt.WindowStaysOnTopHint
    hideOnWindowDeactivate: true
    visible: false

    mainItem: IndexView {
        id: view
        compact: true
        width: implicitWidth
        height: implicitHeight
        appsModel: win.appsModel
        plasmoidItem: win.plasmoidItem
        onCloseRequested: win.close()
        onHeightChanged: Qt.callLater(win.place)
    }

    function screenRect() {
        const c = Plasmoid.containment;
        if (c && c.screenGeometry && c.screenGeometry.width > 0) {
            return c.screenGeometry;
        }
        return Qt.rect(0, 0, Screen.width, Screen.height);
    }
    function place() {
        const g = screenRect();
        x = Math.round(g.x + (g.width - width) / 2);
        // the search box sits a little above the middle, the grid is centered
        const top = view.compact ? g.height * 0.36 : (g.height - height) / 2;
        y = Math.round(g.y + Math.max(top, 0));
    }
    function open() {
        view.compact = true;
        view.reset();
        place();
        visible = true;
        requestActivate();
        view.focusSearch();
    }
    function close() {
        visible = false;
    }
    function toggle() {
        if (visible) {
            close();
        } else {
            open();
        }
    }

    onWidthChanged: if (visible) place()
}

// Lunaria's Alt+Tab. KWin loads this file and gives it the list of windows.
//
// If this file cannot be loaded, Alt+Tab shows nothing at all. So it only uses
// what every Plasma 6 has, and opens Switcher.qml from a component it checks:
// when a Plasma update breaks that one, Simple.qml, a plain list, takes over.
import QtQuick
import org.kde.kwin as KWin

KWin.TabBoxSwitcher {
    id: tabBox

    QtObject {
        id: opener

        readonly property Component full: Qt.createComponent("Switcher.qml")
        readonly property Component simple: Qt.createComponent("Simple.qml")
        readonly property bool shown: tabBox.visible
        property QtObject view: null

        function open(component) {
            if (component.status !== Component.Ready) {
                console.warn("Lunaria switcher:", component.errorString());
                return null;
            }
            // KWin looks for the window among the children of the switcher
            return component.createObject(opener, { switcher: tabBox });
        }
        onShownChanged: {
            if (view) {
                view.destroy();
                view = null;
            }
            if (shown) {
                view = open(full) ?? open(simple);
            }
        }
    }
}

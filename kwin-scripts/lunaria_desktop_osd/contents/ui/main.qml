// Shows Indicator.qml when the virtual desktop changes. It is loaded at the
// first change: nobody with a single desktop pays for it.
import QtQuick
import org.kde.kwin

Loader {
    id: loader

    Connections {
        target: Workspace
        // Plasma 6.7 gives each screen its own desktop, and the last two
        // arguments; older versions only give the previous one
        function onCurrentDesktopChanged(previous, current, screen) {
            if (loader.status === Loader.Null) {
                loader.source = "Indicator.qml";
            }
            if (loader.item) {
                loader.item.show(previous, current ?? Workspace.currentDesktop, screen ?? Workspace.activeScreen);
            }
        }
    }
}

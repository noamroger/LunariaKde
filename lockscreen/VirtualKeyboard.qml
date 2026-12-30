// On-screen keyboard under X11, up to Plasma 6.7. Without this, Qt opens its
// own over the password as soon as the field has the focus. Here it opens only
// when the field is touched. Under Wayland, KWin has its own keyboard.
// Loaded by LockScreen.qml with a Loader.
import QtQuick
import QtQuick.VirtualKeyboard

InputPanel {
    property bool wanted: false
    visible: wanted && active
    enabled: visible
    onActiveChanged: if (!active) { wanted = false; }
}

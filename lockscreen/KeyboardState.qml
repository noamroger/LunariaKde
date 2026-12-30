// Caps Lock and keyboard layouts. Loaded by LockScreen.qml with a Loader.
import QtQuick
import org.kde.plasma.private.keyboardindicator as KeyboardIndicator
import org.kde.plasma.workspace.keyboardlayout

Item {
    id: state
    readonly property bool capsLock: caps.locked
    readonly property var entries: layouts.layoutsList.length < 2 ? [] : layouts.layoutsList.map((l, i) => ({
        text: l.longName,
        glyph: i === layouts.layout ? "M5 12.5 L10 17 L19 7" : "",
        checked: i === layouts.layout,
        run: () => { layouts.layout = i; }
    }))
    KeyboardIndicator.KeyState { id: caps; key: Qt.Key_CapsLock }
    KeyboardLayout { id: layouts }
}

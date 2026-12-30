// Colours of the window. It is an app, not a panel popup: it follows the colour
// scheme of the apps, not the dark glass of the Plasma style.
import QtQuick

QtObject {
    property color accent: "#4781FF"
    property color accentFill: "#2F6BEE"   // behind white words
    property SystemPalette palette: SystemPalette { colorGroup: SystemPalette.Active }
    readonly property bool dark: palette.window.hslLightness < 0.5
    readonly property color window: palette.window
    readonly property color card: dark ? "#17191D" : "#FFFFFF"
    readonly property color text: palette.windowText
    readonly property color muted: Qt.rgba(text.r, text.g, text.b, dark ? 0.62 : 0.66)
    readonly property color line: Qt.rgba(text.r, text.g, text.b, 0.09)
    readonly property color edge: Qt.rgba(text.r, text.g, text.b, 0.25)
    readonly property color hover: Qt.rgba(text.r, text.g, text.b, 0.05)
    readonly property color groove: Qt.rgba(text.r, text.g, text.b, dark ? 0.12 : 0.08)
    readonly property color raised: dark ? "#33383F" : "#FFFFFF"
}

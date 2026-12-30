// Real frosted glass: a blurred copy of what is behind (the wallpaper), a dark
// tint and a light rim. Without a picture to blur, or with software rendering,
// only the tint and the rim remain, so the text on top stays readable.
import QtQuick
import QtQuick.Effects

Item {
    id: frost
    property Item picture: null         // what to blur, in the same window
    property var track                  // bind to what moves the glass: the blurred part follows
    property real radius: height / 2
    property color tint: Theme.glass
    property real tintStrength: 0.48
    property real rimStrength: 0.26
    property real rimWidth: 1

    readonly property bool blurred: !!picture && GraphicsInfo.api !== GraphicsInfo.Software
    readonly property int bleed: 48     // blur a little more than the glass, for clean edges
    property rect area: Qt.rect(0, 0, 1, 1)

    function relayout() {
        if (picture && width > 0 && height > 0) {
            const p = frost.mapToItem(picture, 0, 0);
            area = Qt.rect(p.x - bleed, p.y - bleed, width + 2 * bleed, height + 2 * bleed);
        }
    }
    onTrackChanged: Qt.callLater(relayout)
    onPictureChanged: Qt.callLater(relayout)
    onWidthChanged: Qt.callLater(relayout)
    onHeightChanged: Qt.callLater(relayout)
    Component.onCompleted: Qt.callLater(relayout)

    Loader {
        anchors.fill: parent
        anchors.margins: -frost.bleed
        active: frost.blurred
        sourceComponent: Item {
            ShaderEffectSource {
                id: behind
                anchors.fill: parent
                sourceItem: frost.picture
                sourceRect: frost.area
                textureSize: Qt.size(Math.max(8, Math.round(width / 4)), Math.max(8, Math.round(height / 4)))
                smooth: true
                visible: false
            }
            Item {
                id: mask
                anchors.fill: parent
                visible: false
                layer.enabled: true
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: frost.bleed
                    radius: frost.radius
                }
            }
            MultiEffect {
                anchors.fill: parent
                source: behind
                autoPaddingEnabled: false
                blurEnabled: true
                blur: 1
                blurMax: 64
                saturation: 0.15
                maskEnabled: true
                maskSource: mask
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1
            }
        }
    }
    Rectangle {
        anchors.fill: parent
        radius: frost.radius
        color: Qt.rgba(frost.tint.r, frost.tint.g, frost.tint.b, frost.tintStrength)
        border.width: frost.rimWidth
        border.color: Qt.rgba(1, 1, 1, frost.rimStrength)
        Behavior on color { ColorAnimation { duration: Theme.durationHover } }
    }
}

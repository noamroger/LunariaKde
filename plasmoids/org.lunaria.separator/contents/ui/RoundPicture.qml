// Rounds the corners of a window picture of the task manager. "target" is one
// of its loaders: the picture (X11 or Wayland), its shadow, or something else.
import QtQuick
import QtQuick.Effects

Item {
    id: round
    required property Loader target
    readonly property var picture: target.item
    // where the window is drawn inside the item: the rest is empty
    readonly property rect drawn: {
        if (picture?.paintedRect !== undefined) {               // Wayland
            return picture.paintedRect;
        }
        if (picture?.thumbnailAvailable) {                      // X11
            const w = picture.paintedWidth, h = picture.paintedHeight;
            return Qt.rect((picture.width - w) / 2, (picture.height - h) / 2, w, h);
        }
        return Qt.rect(0, 0, 0, 0);
    }
    readonly property bool isShadow: picture?.samples !== undefined && picture?.verticalOffset !== undefined

    anchors.fill: target
    visible: false
    layer.enabled: target.layer.enabled

    Rectangle {
        x: round.drawn.x; y: round.drawn.y
        width: round.drawn.width; height: round.drawn.height
        radius: 8
    }

    Binding { target: round.target; property: "layer.enabled"; value: round.drawn.width > 0 && round.drawn.height > 0 }
    // Plasma's shadow draws the window a second time, with square corners
    Binding { target: round.target; property: "opacity"; value: 0; when: round.isShadow }
    Component.onCompleted: target.layer.effect = mask
    Component {
        id: mask
        MultiEffect {
            maskEnabled: true
            maskSource: round
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1
        }
    }
}

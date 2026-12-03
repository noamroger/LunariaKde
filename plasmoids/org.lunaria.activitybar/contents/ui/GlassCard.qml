// Popup body: a tinted glass card that covers the whole popup (it extends
// under the Plasma style frame, which stays blurred behind it) and appears
// with a blur-to-sharp, scale and fade animation like in the LunariaOS videos.
import QtQuick
import QtQuick.Effects
import QtQuick.Window
import org.kde.kirigami as Kirigami

Item {
    id: card
    property bool shown: false
    property color tint: "#2F3749"
    property real tintStrength: 0.55
    default property alias content: body.data

    // glass tint over the whole popup window (it covers the Plasma style
    // frame, which stays blurred behind it)
    Rectangle {
        x: -card.origin.x
        y: -card.origin.y
        width: card.Window.width
        height: card.Window.height
        radius: Kirigami.Units.gridUnit * 1.1
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.16)
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.rgba(card.tint.r, card.tint.g, card.tint.b, card.tintStrength) }
            GradientStop { position: 1; color: Qt.rgba(card.tint.r * 0.35, card.tint.g * 0.35, card.tint.b * 0.35, card.tintStrength + 0.25) }
        }
    }

    Item {
        id: body
        anchors.fill: parent
        layer.enabled: card.blur > 0.01
        layer.effect: MultiEffect {
            blurEnabled: true
            blurMax: 48
            blur: card.blur
        }
        opacity: card.reveal
        scale: 0.9 + 0.1 * card.reveal
    }

    // where the card sits inside the popup window
    property point origin: Qt.point(0, 0)
    function relayout() {
        if (card.Window.window) {
            card.origin = card.mapToItem(null, 0, 0);
        }
    }
    onWidthChanged: Qt.callLater(relayout)
    onHeightChanged: Qt.callLater(relayout)
    onVisibleChanged: Qt.callLater(relayout)
    Window.onWidthChanged: Qt.callLater(relayout)
    Window.onHeightChanged: Qt.callLater(relayout)

    property real reveal: 1
    property real blur: 0
    onShownChanged: if (shown) { relayout(); intro.restart(); }

    ParallelAnimation {
        id: intro
        NumberAnimation { target: card; property: "reveal"; from: 0; to: 1; duration: 360; easing.type: Easing.OutCubic }
        NumberAnimation { target: card; property: "blur"; from: 1; to: 0; duration: 520; easing.type: Easing.OutQuad }
    }
}

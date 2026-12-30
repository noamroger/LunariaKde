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
    property color tint: Theme.glass
    property real tintStrength: 0.55
    // the transparency chosen in Lunaria Settings, from clear to solid
    readonly property real level: Theme.glassLevel
    readonly property real strength: level > 0 ? tintStrength + (1 - tintStrength) * level : tintStrength * (1 + level)
    default property alias content: body.data

    // The Plasma style frame of the popup (blurred slate glass) stays visible
    // as a thin rim, as in the LunariaOS videos; the tinted card sits inside.
    // The card grows into the frame margins and keeps a rim of "rim" pixels.
    // Where Plasma removes a frame border (popup glued to a non floating
    // panel or to a screen edge) the card goes to the edge and the corners
    // on that side are square, so nothing of the frame peeks out.
    readonly property real rim: Theme.popupRim
    readonly property real frameRadius: Theme.radiusPopup   // dialogs/background radius in the Lunaria style
    readonly property real cardRadius: frameRadius - rim
    readonly property real marginLeft: origin.x
    readonly property real marginTop: origin.y
    readonly property real marginRight: Math.max(0, card.Window.width - origin.x - card.width)
    readonly property real marginBottom: Math.max(0, card.Window.height - origin.y - card.height)
    readonly property bool openLeft: marginLeft < rim
    readonly property bool openTop: marginTop < rim
    readonly property bool openRight: marginRight < rim
    readonly property bool openBottom: marginBottom < rim

    Rectangle {
        id: glass
        x: -Math.max(0, card.marginLeft - card.rim)
        y: -Math.max(0, card.marginTop - card.rim)
        width: card.width - x + Math.max(0, card.marginRight - card.rim)
        height: card.height - y + Math.max(0, card.marginBottom - card.rim)
        topLeftRadius: card.openTop || card.openLeft ? 0 : card.cardRadius
        topRightRadius: card.openTop || card.openRight ? 0 : card.cardRadius
        bottomLeftRadius: card.openBottom || card.openLeft ? 0 : card.cardRadius
        bottomRightRadius: card.openBottom || card.openRight ? 0 : card.cardRadius
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.14)
        antialiasing: true
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.rgba(card.tint.r, card.tint.g, card.tint.b, card.strength) }
            GradientStop { position: 1; color: Qt.rgba(card.tint.r * 0.35, card.tint.g * 0.35, card.tint.b * 0.35, Math.min(1, card.strength + 0.25 * (1 + Math.min(0, card.level)))) }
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
        scale: Theme.reducedMotion ? 1 : 0.9 + 0.1 * card.reveal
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
        NumberAnimation { target: card; property: "reveal"; from: 0; to: 1; duration: Theme.reducedMotion ? Theme.durationHover : Theme.durationReveal; easing.type: Easing.OutCubic }
        NumberAnimation { target: card; property: "blur"; from: Theme.reducedMotion ? 0 : 1; to: 0; duration: Theme.durationReveal; easing.type: Easing.OutCubic }
    }
}

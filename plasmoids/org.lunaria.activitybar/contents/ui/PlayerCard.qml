// Glass music player tinted by the album cover, with Spotify-like controls:
// shuffle, previous, play/pause, next, repeat (off / all / one), a draggable
// seek bar and a volume slider. Clicking the cover or the player name brings
// the player app to the front.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.private.mpris as Mpris
import org.kde.kirigami as Kirigami
import "lunaria"

GlassCard {
    id: card
    property var player
    property string track
    property string artist
    property string artUrl
    property bool playing
    property color accent: Theme.accent
    tint: accent
    tintStrength: 0.62

    readonly property color accentLight: Qt.lighter(accent, 1.45)
    readonly property real length: player ? player.length : 0
    property real position: 0
    readonly property bool canShuffle: !!player && player.canControl && player.shuffle !== undefined
    readonly property bool canLoop: !!player && player.canControl && player.loopStatus !== undefined
    readonly property int loopStatus: player ? player.loopStatus : Mpris.LoopStatus.None
    readonly property real volume: player && player.volume !== undefined ? player.volume : -1

    function time(us) {
        const s = Math.max(0, Math.floor(us / 1000000));
        return Math.floor(s / 60) + ":" + ("0" + (s % 60)).slice(-2);
    }
    function cycleLoop() {
        if (!player) return;
        player.loopStatus = loopStatus === Mpris.LoopStatus.None ? Mpris.LoopStatus.Playlist
            : loopStatus === Mpris.LoopStatus.Playlist ? Mpris.LoopStatus.Track
            : Mpris.LoopStatus.None;
    }

    Timer {
        interval: 500; repeat: true; triggeredOnStart: true
        running: card.shown && !!card.player && !seek.pressed
        onTriggered: { card.player.updatePosition(); card.position = card.player.position; }
    }

    // a round icon button with a hover pill and a press bounce
    component CtrlButton: Item {
        id: btn
        property string glyph
        property real size: Kirigami.Units.iconSizes.smallMedium
        property bool active: false
        property bool enabledState: true
        property string badge: ""
        signal clicked()
        implicitWidth: size + Kirigami.Units.largeSpacing * 1.6
        implicitHeight: implicitWidth
        opacity: enabledState ? 1 : 0.35
        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: Qt.rgba(1, 1, 1, ma.containsMouse && btn.enabledState ? 0.14 : 0)
            Behavior on color { ColorAnimation { duration: Theme.durationHover } }
        }
        Glyph {
            anchors.centerIn: parent
            width: btn.size; height: btn.size
            name: btn.glyph
            color: btn.active ? card.accentLight : "white"
            scale: ma.pressed ? 0.84 : 1
            Behavior on scale { NumberAnimation { duration: Theme.durationPress; easing.type: Easing.OutCubic } }
        }
        Rectangle { // "on" dot, Spotify style
            visible: btn.active
            width: 4; height: 4; radius: 2
            color: card.accentLight
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 1
        }
        Text {
            visible: btn.badge !== ""
            text: btn.badge
            color: card.accentLight
            font.pixelSize: 9; font.bold: true
            anchors.right: parent.right; anchors.top: parent.top
            anchors.rightMargin: 3; anchors.topMargin: 2
        }
        MouseArea {
            id: ma
            anchors.fill: parent
            hoverEnabled: true
            enabled: btn.enabledState
            cursorShape: Qt.PointingHandCursor
            onClicked: btn.clicked()
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.smallSpacing
        spacing: Kirigami.Units.smallSpacing

        RowLayout {
            spacing: Kirigami.Units.largeSpacing
            Rectangle {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 3.6
                Layout.preferredHeight: Layout.preferredWidth
                radius: Kirigami.Units.gridUnit * 0.6
                color: Qt.rgba(1, 1, 1, 0.12)
                clip: true
                Image { anchors.fill: parent; source: card.artUrl; fillMode: Image.PreserveAspectCrop; visible: card.artUrl !== "" }
                Glyph { anchors.centerIn: parent; width: parent.width / 2.4; height: width; name: "play"; visible: card.artUrl === ""; color: Qt.rgba(1, 1, 1, 0.6) }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    enabled: !!card.player && card.player.canRaise
                    onClicked: card.player.Raise()
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    text: card.track
                    color: "white"
                    font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.35
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }
                PlasmaComponents.Label {
                    Layout.fillWidth: true
                    text: card.artist
                    color: Qt.rgba(1, 1, 1, 0.72)
                    elide: Text.ElideRight
                }
                PlasmaComponents.Label { // player app, click to open it
                    Layout.topMargin: 2
                    visible: !!card.player && (card.player.identity || "") !== ""
                    text: card.player ? card.player.identity : ""
                    color: Qt.rgba(1, 1, 1, raise.containsMouse ? 0.9 : 0.5)
                    font: Kirigami.Theme.smallFont
                    MouseArea {
                        id: raise
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        enabled: !!card.player && card.player.canRaise
                        onClicked: card.player.Raise()
                    }
                }
            }
        }

        RowLayout {
            Layout.topMargin: Kirigami.Units.smallSpacing
            PlasmaComponents.Label { text: card.time(card.position); color: Qt.rgba(1, 1, 1, 0.75); font: Kirigami.Theme.smallFont }
            Item { Layout.fillWidth: true }
            PlasmaComponents.Label { text: card.time(card.length); color: Qt.rgba(1, 1, 1, 0.75); font: Kirigami.Theme.smallFont }
        }

        // seek bar in the album colour, with a ring handle (click or drag)
        Item {
            id: bar
            Layout.fillWidth: true
            Layout.preferredHeight: Kirigami.Units.gridUnit
            readonly property real ratio: card.length > 0 ? Math.max(0, Math.min(1, card.position / card.length)) : 0
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width; height: 5; radius: 2.5
                color: Qt.rgba(0, 0, 0, 0.3)
                Rectangle {
                    width: Math.max(height, parent.width * bar.ratio); height: parent.height; radius: parent.radius
                    color: card.accentLight
                }
            }
            Rectangle {
                x: Math.max(0, Math.min(bar.width - width, bar.width * bar.ratio - width / 2))
                anchors.verticalCenter: parent.verticalCenter
                width: Kirigami.Units.gridUnit * (seek.pressed || seek.containsMouse ? 1.05 : 0.9)
                height: width; radius: width / 2
                color: Qt.darker(card.accent, 1.6)
                border.color: "white"; border.width: 2.5
                Behavior on width { NumberAnimation { duration: Theme.durationHover; easing.type: Easing.OutCubic } }
            }
            MouseArea {
                id: seek
                anchors.fill: parent
                hoverEnabled: true
                enabled: !!card.player && card.player.canSeek && card.length > 0
                cursorShape: Qt.PointingHandCursor
                function at(x) { return card.length * Math.max(0, Math.min(1, x / width)); }
                onPositionChanged: mouse => { if (pressed) card.position = at(mouse.x); }
                onPressed: mouse => card.position = at(mouse.x)
                onReleased: mouse => { card.player.position = at(mouse.x); }
            }
        }

        // shuffle · previous · play/pause · next · repeat
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: Kirigami.Units.largeSpacing
            CtrlButton {
                glyph: "shuffle"
                size: Kirigami.Units.iconSizes.small * 1.15
                enabledState: card.canShuffle
                active: !!card.player && card.player.shuffle === true
                onClicked: card.player.shuffle = !card.player.shuffle
            }
            CtrlButton {
                glyph: "prev"
                enabledState: !!card.player && card.player.canGoPrevious
                onClicked: card.player.Previous()
            }
            CtrlButton {
                glyph: card.playing ? "pause" : "play"
                size: Kirigami.Units.iconSizes.medium
                enabledState: !!card.player && (card.playing ? card.player.canPause : card.player.canPlay)
                onClicked: card.player.PlayPause()
            }
            CtrlButton {
                glyph: "next"
                enabledState: !!card.player && card.player.canGoNext
                onClicked: card.player.Next()
            }
            CtrlButton {
                glyph: "repeat"
                size: Kirigami.Units.iconSizes.small * 1.15
                enabledState: card.canLoop
                active: card.loopStatus !== Mpris.LoopStatus.None
                badge: card.loopStatus === Mpris.LoopStatus.Track ? "1" : ""
                onClicked: card.cycleLoop()
            }
        }

        // volume of the player
        RowLayout {
            Layout.fillWidth: true
            visible: card.volume >= 0
            spacing: Kirigami.Units.smallSpacing
            Glyph {
                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                Layout.preferredHeight: Layout.preferredWidth
                name: card.volume <= 0.001 ? "mute" : "volume"
                color: Qt.rgba(1, 1, 1, 0.8)
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    property real before: 0.6
                    onClicked: {
                        if (card.volume > 0.001) { before = card.volume; card.player.volume = 0; }
                        else card.player.volume = before;
                    }
                }
            }
            Item {
                id: vol
                Layout.fillWidth: true
                Layout.preferredHeight: Kirigami.Units.gridUnit * 0.8
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width; height: 4; radius: 2
                    color: Qt.rgba(0, 0, 0, 0.3)
                    Rectangle {
                        width: parent.width * Math.max(0, Math.min(1, card.volume)); height: parent.height; radius: 2
                        color: Qt.rgba(1, 1, 1, volArea.containsMouse || volArea.pressed ? 0.95 : 0.75)
                    }
                }
                MouseArea {
                    id: volArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    function set(x) { card.player.volume = Math.max(0, Math.min(1, x / width)); }
                    onPressed: mouse => set(mouse.x)
                    onPositionChanged: mouse => { if (pressed) set(mouse.x); }
                    onWheel: wheel => card.player.changeVolume(wheel.angleDelta.y > 0 ? 0.05 : -0.05, false)
                }
            }
        }
    }
}

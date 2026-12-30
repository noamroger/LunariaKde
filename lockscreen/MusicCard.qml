/*
 * Lunaria lock screen music card, as on LunariaOS: a glass card tinted with
 * the album colours (cover, title, artist, a thick seek bar, previous / play /
 * next), and under it a small glass pill with the album name.
 * Loaded through a Loader by LockScreen.qml: without Plasma's MPRIS library
 * the lock screen simply has no card.
 */
import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import QtQuick.Shapes
import org.kde.plasma.private.mpris as Mpris
import org.kde.kirigami as Kirigami
import "lunaria"

Item {
    id: card
    property string fontFamily: "DM Sans"
    property real unit: 1          // scale, 1 = 1080p

    Mpris.Mpris2Model { id: mpris }
    readonly property var player: mpris.currentPlayer
    readonly property bool hasPlayer: !!player && (player.track || "") !== ""
    readonly property bool playing: !!player && player.playbackStatus === Mpris.PlaybackStatus.Playing
    readonly property string artUrl: player ? (player.artUrl || "") : ""
    readonly property real length: player ? player.length : 0
    property real position: 0

    visible: hasPlayer
    implicitWidth: Math.round(560 * unit)
    implicitHeight: column.implicitHeight

    Timer {
        interval: 1000
        repeat: true
        running: card.hasPlayer
        triggeredOnStart: true
        onTriggered: { card.player.updatePosition(); card.position = card.player.position; }
    }
    function time(us) {
        const s = Math.max(0, Math.floor(us / 1000000));
        return Math.floor(s / 60) + ":" + ("0" + (s % 60)).slice(-2);
    }

    Image {
        id: cover
        source: card.artUrl
        visible: false
        asynchronous: true
        sourceSize: Qt.size(96, 96)
        onStatusChanged: if (status === Image.Ready) colors.update()
    }
    Kirigami.ImageColors { id: colors; source: cover }
    // album colour, darkened for the glass (LunariaOS: a deep tinted card)
    readonly property color tint: artUrl !== "" && colors.dominant.a > 0 ? colors.dominant : Theme.accent

    Column {
        id: column
        width: parent.width
        spacing: Math.round(18 * card.unit)

        // the card: an outer dark glass rim around a tinted inner card
        Rectangle {
            id: outer
            width: parent.width
            height: inner.height + 2 * rim
            readonly property real rim: Math.round(12 * card.unit)
            radius: Math.round(46 * card.unit)
            color: Qt.rgba(0.05, 0.07, 0.09, 0.45)
            border.width: Math.max(1, Math.round(2 * card.unit))
            border.color: Qt.rgba(1, 1, 1, 0.22)

            Rectangle {
                id: inner
                x: outer.rim; y: outer.rim
                width: parent.width - 2 * outer.rim
                height: body.implicitHeight + Math.round(48 * card.unit)
                radius: outer.radius - outer.rim
                border.width: 1
                border.color: Qt.rgba(1, 1, 1, 0.10)
                gradient: Gradient {
                    GradientStop { position: 0; color: Qt.rgba(card.tint.r * 0.32, card.tint.g * 0.32, card.tint.b * 0.32, 0.92) }
                    GradientStop { position: 1; color: Qt.rgba(card.tint.r * 0.2, card.tint.g * 0.2, card.tint.b * 0.2, 0.94) }
                }

                ColumnLayout {
                    id: body
                    anchors.fill: parent
                    anchors.margins: Math.round(24 * card.unit)
                    spacing: Math.round(14 * card.unit)

                    RowLayout {
                        spacing: Math.round(24 * card.unit)
                        // cover, rounded
                        Item {
                            Layout.preferredWidth: Math.round(128 * card.unit)
                            Layout.preferredHeight: Layout.preferredWidth
                            Rectangle {
                                anchors.fill: parent
                                radius: Math.round(16 * card.unit)
                                color: Qt.rgba(1, 1, 1, 0.12)
                                visible: card.artUrl === ""
                            }
                            Image {
                                id: art
                                anchors.fill: parent
                                source: card.artUrl
                                fillMode: Image.PreserveAspectCrop
                                sourceSize: Qt.size(256, 256)
                                visible: false
                            }
                            Rectangle {
                                id: artMask
                                anchors.fill: parent
                                radius: Math.round(16 * card.unit)
                                visible: false
                                layer.enabled: true
                            }
                            MultiEffect {
                                anchors.fill: parent
                                source: art
                                maskEnabled: true
                                maskSource: artMask
                                visible: art.status === Image.Ready
                            }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: Math.round(4 * card.unit)
                            Text {
                                Layout.fillWidth: true
                                text: card.player ? card.player.track : ""
                                color: "#FFFFFF"
                                font.family: card.fontFamily
                                font.pixelSize: Math.round(30 * card.unit)
                                font.weight: Font.DemiBold
                                elide: Text.ElideRight
                            }
                            Text {
                                Layout.fillWidth: true
                                text: card.player ? (card.player.artist || "") : ""
                                color: Qt.rgba(1, 1, 1, 0.6)
                                font.family: card.fontFamily
                                font.pixelSize: Math.round(24 * card.unit)
                                elide: Text.ElideRight
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.topMargin: Math.round(6 * card.unit)
                        Text { text: card.time(card.position); color: Qt.rgba(1, 1, 1, 0.75); font.family: card.fontFamily; font.pixelSize: Math.round(20 * card.unit) }
                        Item { Layout.fillWidth: true }
                        Text { text: card.time(card.length); color: Qt.rgba(1, 1, 1, 0.75); font.family: card.fontFamily; font.pixelSize: Math.round(20 * card.unit) }
                    }

                    // thick seek bar with a white ring knob
                    Item {
                        id: seek
                        Layout.fillWidth: true
                        Layout.preferredHeight: Math.round(30 * card.unit)
                        readonly property real ratio: card.length > 0 ? Math.max(0, Math.min(1, card.position / card.length)) : 0
                        Rectangle {
                            id: track
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width
                            height: Math.round(18 * card.unit)
                            radius: height / 2
                            color: Qt.rgba(0, 0, 0, 0.35)
                            Rectangle {
                                width: Math.max(height, seek.ratio * parent.width)
                                height: parent.height
                                radius: height / 2
                                color: Qt.rgba(Math.min(1, card.tint.r * 0.9 + 0.15), card.tint.g * 0.6, card.tint.b * 0.6, 0.55)
                            }
                        }
                        Rectangle {
                            width: Math.round(30 * card.unit); height: width
                            radius: width / 2
                            x: seek.ratio * (parent.width - width)
                            anchors.verticalCenter: parent.verticalCenter
                            color: Qt.rgba(card.tint.r * 0.4, card.tint.g * 0.35, card.tint.b * 0.35, 1)
                            border.width: Math.round(5 * card.unit)
                            border.color: "#FFFFFF"
                        }
                        MouseArea {
                            anchors.fill: parent
                            enabled: !!card.player && card.player.canSeek && card.length > 0
                            function at(x) { return card.length * Math.max(0, Math.min(1, x / width)); }
                            onPressed: mouse => card.position = at(mouse.x)
                            onPositionChanged: mouse => { if (pressed) card.position = at(mouse.x); }
                            onReleased: mouse => { card.player.position = at(mouse.x); }
                        }
                    }

                    // previous / play-pause / next, filled white glyphs
                    Row {
                        Layout.alignment: Qt.AlignHCenter
                        Layout.topMargin: Math.round(6 * card.unit)
                        spacing: Math.round(56 * card.unit)
                        component Glyph: Item {
                            id: g
                            property string path
                            property bool enabledState: true
                            signal clicked()
                            width: Math.round(48 * card.unit); height: width
                            opacity: enabledState ? (gm.pressed ? 0.6 : 1) : 0.35
                            Shape {
                                anchors.centerIn: parent
                                width: 24; height: 24
                                scale: g.width / 24 * 0.95
                                preferredRendererType: Shape.CurveRenderer
                                ShapePath {
                                    fillColor: "#FFFFFF"
                                    strokeColor: "#FFFFFF"
                                    strokeWidth: 1.2
                                    joinStyle: ShapePath.RoundJoin
                                    PathSvg { path: g.path }
                                }
                            }
                            MouseArea { id: gm; anchors.fill: parent; enabled: g.enabledState; cursorShape: Qt.PointingHandCursor; onClicked: g.clicked() }
                        }
                        Glyph {
                            path: "M4 4.5 V19.5 M18.5 5 L7.5 12 L18.5 19 Z"
                            enabledState: !!card.player && card.player.canGoPrevious
                            onClicked: card.player.Previous()
                        }
                        Glyph {
                            path: card.playing ? "M6.5 4.5 H9.5 V19.5 H6.5 Z M14.5 4.5 H17.5 V19.5 H14.5 Z" : "M7 4.5 L19 12 L7 19.5 Z"
                            enabledState: !!card.player && (card.playing ? card.player.canPause : card.player.canPlay)
                            onClicked: card.player.PlayPause()
                        }
                        Glyph {
                            path: "M20 4.5 V19.5 M5.5 5 L16.5 12 L5.5 19 Z"
                            enabledState: !!card.player && card.player.canGoNext
                            onClicked: card.player.Next()
                        }
                    }
                }
            }
        }

        // album pill
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: albumText.text !== ""
            height: Math.round(56 * card.unit)
            width: albumRow.implicitWidth + Math.round(36 * card.unit)
            radius: height / 2
            color: Qt.rgba(1, 1, 1, 0.14)
            border.width: Math.max(1, Math.round(2 * card.unit))
            border.color: Qt.rgba(1, 1, 1, 0.2)
            Row {
                id: albumRow
                anchors.centerIn: parent
                spacing: Math.round(14 * card.unit)
                Rectangle {
                    width: Math.round(36 * card.unit); height: width
                    radius: Math.round(9 * card.unit)
                    anchors.verticalCenter: parent.verticalCenter
                    color: Qt.rgba(1, 1, 1, 0.15)
                    clip: true
                    Image { anchors.fill: parent; source: card.artUrl; fillMode: Image.PreserveAspectCrop; sourceSize: Qt.size(72, 72) }
                }
                Text {
                    id: albumText
                    anchors.verticalCenter: parent.verticalCenter
                    text: card.player ? (card.player.album || "") : ""
                    color: "#FFFFFF"
                    font.family: card.fontFamily
                    font.pixelSize: Math.round(26 * card.unit)
                    elide: Text.ElideRight
                    width: Math.min(implicitWidth, card.width * 0.8)
                }
            }
        }
    }
}

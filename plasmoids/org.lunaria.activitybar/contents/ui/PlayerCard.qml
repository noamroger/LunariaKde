// Glass music player tinted by the album cover.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

GlassCard {
    id: card
    property var player
    property string track
    property string artist
    property string artUrl
    property bool playing
    property color accent: "#2F7BF5"
    tint: accent
    tintStrength: 0.62

    function time(us) {
        const s = Math.max(0, Math.floor(us / 1000000));
        return Math.floor(s / 60) + ":" + ("0" + (s % 60)).slice(-2);
    }
    readonly property real length: player ? player.length : 0
    property real position: 0
    Timer {
        interval: 500; repeat: true; triggeredOnStart: true
        running: card.shown && !!card.player
        onTriggered: { card.player.updatePosition(); card.position = card.player.position; }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.smallSpacing
        spacing: Kirigami.Units.smallSpacing * 2

        RowLayout {
            spacing: Kirigami.Units.largeSpacing
            Rectangle {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 3.6
                Layout.preferredHeight: Layout.preferredWidth
                radius: Kirigami.Units.gridUnit * 0.6
                color: Qt.rgba(1, 1, 1, 0.12)
                clip: true
                Image { anchors.fill: parent; source: card.artUrl; fillMode: Image.PreserveAspectCrop; visible: card.artUrl !== "" }
                Kirigami.Icon { anchors.centerIn: parent; width: parent.width / 2; height: width; source: "media-album-cover"; visible: card.artUrl === "" }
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
                    color: Qt.rgba(1, 1, 1, 0.7)
                    elide: Text.ElideRight
                }
            }
        }

        RowLayout {
            PlasmaComponents.Label { text: card.time(card.position); color: Qt.rgba(1, 1, 1, 0.75); font: Kirigami.Theme.smallFont }
            Item { Layout.fillWidth: true }
            PlasmaComponents.Label { text: card.time(card.length); color: Qt.rgba(1, 1, 1, 0.75); font: Kirigami.Theme.smallFont }
        }

        // progress bar in the album colour, with a ring handle
        Item {
            id: bar
            Layout.fillWidth: true
            Layout.preferredHeight: Kirigami.Units.gridUnit
            readonly property real ratio: card.length > 0 ? Math.min(1, card.position / card.length) : 0
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width; height: 5; radius: 2.5
                color: Qt.rgba(0, 0, 0, 0.3)
                Rectangle {
                    width: parent.width * bar.ratio; height: parent.height; radius: parent.radius
                    color: Qt.lighter(card.accent, 1.35)
                }
            }
            Rectangle {
                x: bar.width * bar.ratio - width / 2
                anchors.verticalCenter: parent.verticalCenter
                width: Kirigami.Units.gridUnit * 0.95; height: width; radius: width / 2
                color: Qt.darker(card.accent, 1.6)
                border.color: "white"; border.width: 2.5
            }
            MouseArea {
                anchors.fill: parent
                enabled: !!card.player && card.player.canSeek
                onClicked: mouse => {
                    card.player.position = card.length * mouse.x / width;
                    card.position = card.player.position;
                }
            }
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: Kirigami.Units.gridUnit * 1.4
            Repeater {
                model: [
                    { icon: "media-skip-backward", act: "prev" },
                    { icon: card.playing ? "media-playback-pause" : "media-playback-start", act: "play" },
                    { icon: "media-skip-forward", act: "next" }
                ]
                delegate: Kirigami.Icon {
                    required property var modelData
                    Layout.preferredWidth: Kirigami.Units.iconSizes.medium
                    Layout.preferredHeight: Layout.preferredWidth
                    source: modelData.icon
                    color: "white"
                    isMask: true
                    scale: ma.pressed ? 0.85 : (ma.containsMouse ? 1.12 : 1)
                    Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutBack } }
                    MouseArea {
                        id: ma
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            if (!card.player) return;
                            if (modelData.act === "prev") card.player.Previous();
                            else if (modelData.act === "next") card.player.Next();
                            else card.player.PlayPause();
                        }
                    }
                }
            }
        }
    }
}

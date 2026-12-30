// Sound: volume of the output and of the microphone, choice of the devices,
// and the volume of each app that is playing.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.private.volume
import "lunaria"

Page {
    id: page
    required property var volume
    title: i18n("Sound")
    kcm: "kcm_pulseaudio"

    SinkModel { id: sinks }
    SourceModel { id: sources }
    SinkInputModel { id: streams }

    function deviceIcon(name) {
        const n = String(name).toLowerCase();
        return /head|ear|airpod|casque|buds|wh-|wf-/.test(n) ? "audio-headphones-symbolic"
            : /hdmi|displayport|dell|display|monitor|tv/.test(n) ? "video-display-symbolic" : "audio-speakers-symbolic";
    }

    component Heading: PlasmaComponents.Label {
        Layout.topMargin: Kirigami.Units.smallSpacing
        Layout.leftMargin: Kirigami.Units.smallSpacing
        color: Qt.rgba(1, 1, 1, 0.68)
        font: Kirigami.Theme.smallFont
    }
    // output or microphone: click to use it
    component DeviceRow: ListRow {
        required property var model
        property bool input: false
        Layout.fillWidth: true
        readonly property var object: model.PulseObject
        visible: model.Name !== "auto_null" && !(object && object.virtualDevice)
        icon: input ? "audio-input-microphone-symbolic" : page.deviceIcon(title)
        title: model.Description || model.Name || ""
        selected: !!model.Default
        clickable: !selected
        onClicked: object.default = true
        Kirigami.Icon {
            visible: parent.parent.parent.parent.selected
            Layout.preferredWidth: Kirigami.Units.iconSizes.small
            Layout.preferredHeight: Layout.preferredWidth
            source: "checkmark-symbolic"
            color: Theme.accentHover
            isMask: true
        }
    }

    Flickable {
        id: scroll
        Layout.fillWidth: true
        Layout.fillHeight: true
        contentHeight: column.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: column
            width: scroll.width
            spacing: Kirigami.Units.smallSpacing * 1.5

            SliderRow {
                Layout.fillWidth: true
                visible: page.volume.available
                icon: page.volume.iconName
                iconLabel: page.volume.muted ? i18n("Unmute") : i18n("Mute")
                label: i18n("Volume")
                value: page.volume.level
                dimmed: page.volume.muted
                onMoved: v => page.volume.setLevel(page.volume.sink, v)
                onIconClicked: page.volume.toggleMute()
            }
            Heading { text: i18n("Output") }
            Repeater {
                model: sinks
                delegate: DeviceRow {}
            }
            Heading { text: i18n("Apps"); visible: apps.count > 0 }
            Repeater {
                id: apps
                model: streams
                delegate: ColumnLayout {
                    id: app
                    required property var model
                    readonly property var client: model.Client
                    Layout.fillWidth: true
                    visible: !model.VirtualStream
                    spacing: 0
                    PlasmaComponents.Label {
                        Layout.fillWidth: true
                        Layout.leftMargin: Kirigami.Units.smallSpacing
                        text: (app.client && app.client.name) || app.model.Name || ""
                        textFormat: Text.PlainText
                        color: Theme.glassText
                        elide: Text.ElideRight
                    }
                    SliderRow {
                        Layout.fillWidth: true
                        readonly property var stream: app.model.PulseObject
                        value: app.model.Volume / PulseAudio.NormalVolume
                        dimmed: app.model.Muted
                        icon: page.volume.iconFor(value, dimmed)
                        iconLabel: dimmed ? i18n("Unmute") : i18n("Mute")
                        label: i18n("Volume of %1", (app.client && app.client.name) || "")
                        onMoved: v => page.volume.setLevel(stream, v)
                        onIconClicked: stream.muted = !stream.muted
                    }
                }
            }
            Heading { text: i18n("Microphone"); visible: mic.present }
            SliderRow {
                id: mic
                Layout.fillWidth: true
                readonly property var source: PreferredDevice.source
                readonly property bool present: !!source && !/\.monitor$/.test(source.name)
                visible: present
                value: source ? source.volume / PulseAudio.NormalVolume : 0
                dimmed: !!source && source.muted
                icon: dimmed ? "microphone-sensitivity-muted-symbolic" : "audio-input-microphone-symbolic"
                iconLabel: dimmed ? i18n("Unmute the microphone") : i18n("Mute the microphone")
                label: i18n("Microphone")
                onMoved: v => page.volume.setLevel(source, v)
                onIconClicked: source.muted = !source.muted
            }
            Repeater {
                model: sources
                delegate: DeviceRow {
                    input: true
                    visible: !/\.monitor$/.test(model.Name) && !(object && object.virtualDevice)
                }
            }
        }
    }
}

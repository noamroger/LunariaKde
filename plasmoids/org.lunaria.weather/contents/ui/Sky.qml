// Live sky behind the current conditions: a gradient for the weather and the
// time of day, soft drifting clouds, sun rays on clear days, rain or snow.
// Everything is drawn here: no pictures.
import QtQuick
import QtQuick.Effects
import "lunaria"

Item {
    id: sky
    property string kind: "cloudy"     // clear, cloudy, fog, rain, snow, storm
    property bool night: false
    property color topColor: "#3F8EF0"
    property color bottomColor: "#7DB5F5"
    property bool animate: true

    readonly property real cloudiness: kind === "clear" ? 0.35
        : kind === "partly" ? 0.6 : kind === "cloudy" ? 0.8 : kind === "fog" ? 1.0 : 0.95
    readonly property color cloudColor: night || kind === "storm" || kind === "rain"
        ? Qt.rgba(0.78, 0.82, 0.9, 1) : "white"

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0; color: sky.topColor; Behavior on color { ColorAnimation { duration: Theme.durationScene; easing.type: Easing.OutCubic } } }
            GradientStop { position: 1; color: sky.bottomColor; Behavior on color { ColorAnimation { duration: Theme.durationScene; easing.type: Easing.OutCubic } } }
        }
    }

    // sun rays (clear and partly cloudy days)
    Item {
        anchors.fill: parent
        visible: !sky.night && (sky.kind === "clear" || sky.kind === "partly")
        opacity: sky.kind === "clear" ? 0.55 : 0.4
        Repeater {
            model: 5
            Rectangle {
                required property int index
                x: sky.width * (0.62 + index * 0.07)
                y: -sky.height * 0.3
                width: sky.width * (0.025 + (index % 2) * 0.02)
                height: sky.height * 1.8
                rotation: 28 + index * 3
                transformOrigin: Item.Top
                gradient: Gradient {
                    GradientStop { position: 0; color: Qt.rgba(1, 1, 1, 0.55) }
                    GradientStop { position: 0.7; color: Qt.rgba(1, 1, 1, 0) }
                }
            }
        }
        layer.enabled: true
        layer.effect: MultiEffect { blurEnabled: true; blurMax: 32; blur: 1 }
    }

    // stars at night
    Repeater {
        model: sky.night && (sky.kind === "clear" || sky.kind === "partly") ? 26 : 0
        Rectangle {
            required property int index
            readonly property real r1: ((index * 7919) % 997) / 997
            readonly property real r2: ((index * 104729) % 991) / 991
            x: r1 * sky.width
            y: r2 * sky.height * 0.7
            width: 1.5 + (index % 3) * 0.6; height: width; radius: width / 2
            color: "white"
            opacity: 0.25 + (index % 4) * 0.12
        }
    }

    // clouds: blurred white blobs drifting slowly to the right
    Item {
        id: clouds
        anchors.fill: parent
        opacity: sky.cloudiness * (sky.night ? 0.55 : 0.9)
        Repeater {
            model: [
                // x, y, width, height (in parts of the sky), speed
                [-0.05, 0.12, 0.30, 0.22, 1.0],
                [0.08, 0.22, 0.22, 0.20, 1.0],
                [0.15, 0.02, 0.20, 0.16, 0.7],
                [0.78, 0.30, 0.18, 0.15, 1.3],
                [0.86, 0.20, 0.14, 0.14, 1.3],
                [0.45, 0.62, 0.30, 0.20, 0.8],
                [0.62, 0.05, 0.16, 0.12, 0.6],
                [0.30, 0.40, 0.14, 0.10, 1.1]
            ]
            Rectangle {
                required property var modelData
                required property int index
                property real drift: 0
                x: (modelData[0] + drift) * sky.width
                y: modelData[1] * sky.height
                width: modelData[2] * sky.width
                height: Math.max(modelData[3] * sky.height, width * 0.45)
                radius: height / 2
                color: sky.cloudColor
                opacity: sky.kind === "clear" && index > 3 ? 0 : 0.85
                Behavior on opacity { NumberAnimation { duration: Theme.durationScene; easing.type: Easing.OutCubic } }
                SequentialAnimation on drift {
                    running: sky.animate && !Theme.still
                    loops: Animation.Infinite
                    NumberAnimation { to: 0.04 * modelData[4]; duration: 26000 / modelData[4]; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 0; duration: 26000 / modelData[4]; easing.type: Easing.InOutSine }
                }
            }
        }
        layer.enabled: true
        layer.effect: MultiEffect { blurEnabled: true; blurMax: 64; blur: 1 }
    }

    // rain streaks or snow flakes
    Item {
        anchors.fill: parent
        visible: sky.kind === "rain" || sky.kind === "storm" || sky.kind === "snow"
        clip: true
        Repeater {
            model: parent.visible ? 40 : 0
            Rectangle {
                id: drop
                required property int index
                readonly property bool snow: sky.kind === "snow"
                readonly property real r1: ((index * 7919) % 997) / 997
                readonly property real r2: ((index * 6151) % 983) / 983
                x: r1 * sky.width
                y: r2 * sky.height   // when it does not fall
                width: snow ? 4 : 1.5
                height: snow ? 4 : 14
                radius: snow ? 2 : 1
                rotation: snow ? 0 : 12
                color: Qt.rgba(1, 1, 1, snow ? 0.8 : 0.45)
                NumberAnimation on y {
                    running: sky.animate && !Theme.still
                    loops: Animation.Infinite
                    from: -20 - drop.r2 * sky.height
                    to: sky.height + 20
                    duration: (drop.snow ? 7000 : 1300) + drop.r2 * 900
                }
            }
        }
    }
}

// Network and battery in the top right corner, as on the LunariaOS lock screen.
import QtQuick
import QtQuick.Shapes

Row {
    id: row
    property real unit: 1
    property string fontFamily: "DM Sans"
    property color color: "#FFFFFF"
    readonly property var network: networkLoader.item
    readonly property var battery: batteryLoader.item
    readonly property bool low: !!battery && battery.percent <= 15 && !battery.charging

    spacing: Math.round(14 * unit)

    // Each part is loaded once its service has answered, so that a missing or
    // frozen one never holds the password field
    component Check: Loader {
        property string service
        readonly property bool answers: !!item && item.answers
        Component.onCompleted: setSource("ServiceCheck.qml", { service: service })
    }
    Check { id: networkCheck; service: "org.freedesktop.NetworkManager" }
    Check { id: batteryCheck; service: "org.freedesktop.UPower" }
    Loader { id: networkLoader; active: networkCheck.answers; asynchronous: true; source: "StatusNetwork.qml" }
    Loader { id: batteryLoader; active: batteryCheck.answers; asynchronous: true; source: "StatusBattery.qml" }

    component Line: ShapePath {
        strokeWidth: 2.4
        fillColor: "transparent"
        capStyle: ShapePath.RoundCap
        joinStyle: ShapePath.RoundJoin
    }
    component Glyph: Shape {
        anchors.verticalCenter: parent.verticalCenter
        width: Math.round(26 * row.unit)
        height: width
        preferredRendererType: Shape.CurveRenderer
        readonly property real k: width / 24
    }

    Glyph {
        id: wifi
        visible: !!row.network && row.network.present && row.network.wireless
        readonly property int level: visible ? row.network.strength : 0
        function shade(min) { return Qt.rgba(row.color.r, row.color.g, row.color.b, level >= min ? 1 : 0.35); }
        Line { strokeColor: wifi.shade(70); scale: Qt.size(wifi.k, wifi.k); PathSvg { path: "M2.5 9.2 A14 14 0 0 1 21.5 9.2" } }
        Line { strokeColor: wifi.shade(35); scale: Qt.size(wifi.k, wifi.k); PathSvg { path: "M6.2 13.2 A8.5 8.5 0 0 1 17.8 13.2" } }
        Line { strokeColor: wifi.shade(0); fillColor: strokeColor; scale: Qt.size(wifi.k, wifi.k); PathSvg { path: "M12 17.6 m-0.8 0 a0.8 0.8 0 1 0 1.6 0 a0.8 0.8 0 1 0 -1.6 0" } }
    }
    Glyph {
        id: wire
        visible: !!row.network && row.network.present && row.network.wired
        Line { strokeColor: row.color; strokeWidth: 2; scale: Qt.size(wire.k, wire.k); PathSvg { path: "M9 3.5 H15 V8.5 H9 Z M4 15.5 H10 V20.5 H4 Z M14 15.5 H20 V20.5 H14 Z M12 8.5 V12 M7 15.5 V12 H17 V15.5" } }
    }
    Row {
        visible: !!row.battery && row.battery.present
        spacing: Math.round(6 * row.unit)
        // upright battery that fills from the bottom
        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.round(14 * row.unit)
            height: Math.round(24 * row.unit)
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.round(parent.width * 0.45)
                height: Math.round(parent.height * 0.16)
                radius: Math.round(1.5 * row.unit)
                color: row.color
            }
            Rectangle {
                y: Math.round(parent.height * 0.12)
                width: parent.width
                height: parent.height - y
                radius: Math.round(3.5 * row.unit)
                color: Qt.rgba(row.color.r, row.color.g, row.color.b, 0.35)
                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: Math.max(2 * radius, parent.height * (row.battery ? row.battery.percent : 0) / 100)
                    radius: parent.radius
                    color: row.low ? Theme.negative : row.battery && row.battery.charging ? Theme.positive : row.color
                }
            }
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            readonly property int percent: row.battery ? row.battery.percent : 0
            text: typeof i18nd === "function" ? i18nd("lunaria", "%1%", percent) : percent + "%"   // no i18nd() at login
            color: row.color
            font.family: row.fontFamily
            font.pixelSize: Math.round(22 * row.unit)
            font.weight: Font.Medium
        }
    }
}

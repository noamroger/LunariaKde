// Round button in a corner of the screen and the glass menu it opens above it.
//   entries: [{ text, glyph, checked, run: () => ... }]
// It hides itself when there is nothing to choose.
import QtQuick
import QtQuick.Shapes

Item {
    id: menu
    property var entries: []
    property string glyph: ""
    property string label: ""
    property bool alignRight: false
    property real unit: 1
    property string fontFamily: "DM Sans"
    property Item picture: null
    property bool open: false
    signal closed()                     // give the keyboard back to the password

    visible: !!entries && entries.length > 0
    implicitWidth: button.size
    implicitHeight: button.size
    function close() {
        if (open) {
            open = false;
            closed();
        }
    }
    function strip(s) { return s.replace(/\s*\(&.\)|&/g, ""); }
    onOpenChanged: if (open) { list.current = -1; card.forceActiveFocus(); }

    SessionButton {
        id: button
        size: Math.round(52 * menu.unit)
        glyph: menu.glyph
        label: menu.label
        picture: menu.picture
        track: [menu.x, menu.y]
        onClicked: menu.open ? menu.close() : menu.open = true
    }

    FocusScope {
        id: card
        anchors.bottom: button.top
        anchors.bottomMargin: Math.round(12 * menu.unit)
        anchors.left: menu.alignRight ? undefined : button.left
        anchors.right: menu.alignRight ? button.right : undefined
        width: Math.round(Math.max(230 * menu.unit, list.widest) + 2 * list.x)
        height: list.height + 2 * list.y
        visible: opacity > 0
        enabled: menu.open
        opacity: menu.open ? 1 : 0
        scale: menu.open ? 1 : 0.92
        transformOrigin: menu.alignRight ? Item.BottomRight : Item.BottomLeft
        Behavior on opacity { NumberAnimation { duration: Theme.durationHover } }
        Behavior on scale { NumberAnimation { duration: Theme.durationResize; easing.type: Easing.OutCubic } }

        Keys.onEscapePressed: menu.close()
        Keys.onDownPressed: list.current = (list.current + 1) % menu.entries.length
        Keys.onUpPressed: list.current = (Math.max(list.current, 0) + menu.entries.length - 1) % menu.entries.length
        Keys.onReturnPressed: list.run(list.current)
        Keys.onEnterPressed: list.run(list.current)

        Frost {
            anchors.fill: parent
            radius: Math.round(Theme.radiusPopup * menu.unit)
            picture: menu.picture
            track: [menu.x, menu.y, menu.open]
            tintStrength: 0.62
        }
        MouseArea { anchors.fill: parent }  // clicks between the rows do nothing
        Column {
            id: list
            x: Math.round(8 * menu.unit)
            y: x
            width: parent.width - 2 * x
            property int current: -1
            property real widest: 0
            function run(i) {
                if (i >= 0 && i < menu.entries.length) {
                    const action = menu.entries[i].run;
                    menu.close();
                    action();
                }
            }
            Repeater {
                model: menu.entries
                delegate: Rectangle {
                    id: row
                    required property int index
                    required property var modelData
                    readonly property bool lit: list.current === index
                    width: list.width
                    height: Math.round(46 * menu.unit)
                    radius: Math.round(Theme.radiusItem * menu.unit)
                    color: modelData.checked ? Theme.accent : Qt.rgba(1, 1, 1, lit ? 0.14 : 0)
                    border.width: modelData.checked && lit ? 1 : 0
                    border.color: Theme.glassText
                    Accessible.role: Accessible.MenuItem
                    Accessible.name: name.text
                    Accessible.onPressAction: list.run(index)

                    Shape {
                        id: icon
                        x: Math.round(12 * menu.unit) + (width * scale - width) / 2
                        anchors.verticalCenter: parent.verticalCenter
                        width: 24; height: 24
                        scale: menu.unit * 0.9
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            strokeColor: Theme.glassText
                            strokeWidth: 1.9
                            fillColor: "transparent"
                            capStyle: ShapePath.RoundCap
                            joinStyle: ShapePath.RoundJoin
                            PathSvg { path: row.modelData.glyph || "" }
                        }
                    }
                    Text {
                        id: name
                        x: Math.round(48 * menu.unit)
                        width: Math.min(implicitWidth, Math.round(420 * menu.unit))
                        anchors.verticalCenter: parent.verticalCenter
                        text: menu.strip(row.modelData.text)
                        elide: Text.ElideRight
                        color: Theme.glassText
                        font.family: menu.fontFamily
                        font.pixelSize: Math.round(18 * menu.unit)
                        font.weight: Font.Medium
                        Component.onCompleted: list.widest = Math.max(list.widest, x + width + 16 * menu.unit)
                    }
                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: list.current = row.index
                        onClicked: list.run(row.index)
                    }
                }
            }
        }
    }
}

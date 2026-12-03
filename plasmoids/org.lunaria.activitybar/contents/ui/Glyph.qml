// Media glyphs drawn in a 24×24 box, so they look the same whatever the
// icon theme (some themes draw outlined or circled media icons).
import QtQuick
import QtQuick.Shapes

Item {
    id: glyph
    property string name: "play"
    property color color: "white"
    implicitWidth: 24
    implicitHeight: 24

    readonly property var fills: ({
        "play":   "M7.5 4.6 Q6.5 4 6.5 5.2 L6.5 18.8 Q6.5 20 7.5 19.4 L19 12.8 Q20 12 19 11.2 Z",
        "pause":  "M6 4.5 H9.6 Q10.2 4.5 10.2 5.1 V18.9 Q10.2 19.5 9.6 19.5 H6 Q5.4 19.5 5.4 18.9 V5.1 Q5.4 4.5 6 4.5 Z M14.4 4.5 H18 Q18.6 4.5 18.6 5.1 V18.9 Q18.6 19.5 18 19.5 H14.4 Q13.8 19.5 13.8 18.9 V5.1 Q13.8 4.5 14.4 4.5 Z",
        "next":   "M4.5 5.6 Q4.5 4.6 5.4 5.2 L15 11.3 Q15.8 12 15 12.7 L5.4 18.8 Q4.5 19.4 4.5 18.4 Z M17 5 H19.2 V19 H17 Z",
        "prev":   "M19.5 5.6 Q19.5 4.6 18.6 5.2 L9 11.3 Q8.2 12 9 12.7 L18.6 18.8 Q19.5 19.4 19.5 18.4 Z M7 5 H4.8 V19 H7 Z",
        "volume": "M3.5 9.2 H7.3 L12 5.2 V18.8 L7.3 14.8 H3.5 Z",
        "mute":   "M3.5 9.2 H7.3 L12 5.2 V18.8 L7.3 14.8 H3.5 Z"
    })
    readonly property var strokes: ({
        "shuffle": "M3 7.5 H6.5 L16.5 16.5 H20 M3 16.5 H6.5 L9.6 13.7 M13.4 10.3 L16.5 7.5 H20 M17.8 5 L20.3 7.5 L17.8 10 M17.8 14 L20.3 16.5 L17.8 19",
        "repeat":  "M4 11.5 V9.5 Q4 7 6.5 7 H19.5 M17 4.5 L19.5 7 L17 9.5 M20 12.5 V14.5 Q20 17 17.5 17 H4.5 M7 19.5 L4.5 17 L7 14.5",
        "volume":  "M15.2 9 Q16.8 12 15.2 15 M17.8 6.6 Q21.2 12 17.8 17.4",
        "mute":    "M15.5 9.5 L20.5 14.5 M20.5 9.5 L15.5 14.5"
    })

    Shape {
        width: 24; height: 24
        scale: Math.min(glyph.width, glyph.height) / 24
        transformOrigin: Item.TopLeft
        x: (glyph.width - 24 * scale) / 2
        y: (glyph.height - 24 * scale) / 2
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: glyph.fills[glyph.name] ? glyph.color : "transparent"
            strokeColor: "transparent"
            PathSvg { path: glyph.fills[glyph.name] || "" }
        }
        ShapePath {
            fillColor: "transparent"
            strokeColor: glyph.strokes[glyph.name] ? glyph.color : "transparent"
            strokeWidth: 2
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: glyph.strokes[glyph.name] || "" }
        }
    }
}

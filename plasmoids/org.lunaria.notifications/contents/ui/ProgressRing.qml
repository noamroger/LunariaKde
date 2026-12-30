// A circle drawn up to "value" (0 to 1).
import QtQuick
import QtQuick.Shapes
import "lunaria"

Shape {
    id: shape
    property real value: 0
    property real thickness: 2
    property color color: Theme.accentHover
    preferredRendererType: Shape.CurveRenderer
    ShapePath {
        strokeColor: shape.color
        strokeWidth: shape.thickness
        fillColor: "transparent"
        capStyle: ShapePath.RoundCap
        PathAngleArc {
            centerX: shape.width / 2; centerY: shape.height / 2
            radiusX: (shape.width - shape.thickness) / 2; radiusY: radiusX
            startAngle: -90
            sweepAngle: 360 * Math.max(0.02, Math.min(1, shape.value))
        }
    }
}

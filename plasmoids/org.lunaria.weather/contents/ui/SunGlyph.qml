// Small sunrise / sunset glyph: half sun on the horizon with rays and an arrow
import QtQuick

Canvas {
    id: glyph
    property bool rise: true
    property color color: "white"
    onColorChanged: requestPaint()
    onRiseChanged: requestPaint()
    onPaint: {
        const c = getContext("2d");
        const s = width;
        c.reset();
        c.strokeStyle = glyph.color;
        c.fillStyle = glyph.color;
        c.lineWidth = Math.max(1.2, s / 14);
        c.lineCap = "round";
        const cx = s / 2, cy = s * 0.78, r = s * 0.2;
        // horizon
        c.beginPath(); c.moveTo(s * 0.08, cy); c.lineTo(s * 0.92, cy); c.stroke();
        // half sun
        c.beginPath(); c.arc(cx, cy, r, Math.PI, 0); c.fill();
        // rays
        for (const a of [-150, -120, -60, -30]) {
            const t = a * Math.PI / 180;
            c.beginPath();
            c.moveTo(cx + Math.cos(t) * r * 1.55, cy + Math.sin(t) * r * 1.55);
            c.lineTo(cx + Math.cos(t) * r * 2.1, cy + Math.sin(t) * r * 2.1);
            c.stroke();
        }
        // arrow
        const top = s * 0.06, bottom = s * 0.36, head = s * 0.1;
        c.beginPath(); c.moveTo(cx, top); c.lineTo(cx, bottom); c.stroke();
        c.beginPath();
        if (glyph.rise) {
            c.moveTo(cx - head, top + head); c.lineTo(cx, top); c.lineTo(cx + head, top + head);
        } else {
            c.moveTo(cx - head, bottom - head); c.lineTo(cx, bottom); c.lineTo(cx + head, bottom - head);
        }
        c.stroke();
    }
}

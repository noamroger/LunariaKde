// Colour weather icon drawn in code (sun, moon, cloud, rain, snow, storm,
// fog), so it looks the same with every icon theme.
import QtQuick
import "weather.js" as W

Canvas {
    id: icon
    property int code: 0
    property bool isDay: true
    implicitWidth: 24
    implicitHeight: 24

    readonly property string kind: W.kind(code)
    // what to draw
    readonly property bool sun: code <= 2 || code === 51 || code === 61 || code === 80 || code === 71 || code === 85
    readonly property bool cloud: code >= 1
    readonly property bool bigCloud: code === 3 || code >= 45
    readonly property bool dark: kind === "storm" || code === 65 || code === 82

    onCodeChanged: requestPaint()
    onIsDayChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    function drawCloud(c, x, y, s, top, bottom) {
        // x, y: left of the base line; s: width
        const g = c.createLinearGradient(0, y - s * 0.55, 0, y);
        g.addColorStop(0, top);
        g.addColorStop(1, bottom);
        c.fillStyle = g;
        c.beginPath();
        c.moveTo(x + s * 0.18, y);
        c.arc(x + s * 0.2, y - s * 0.18, s * 0.18, Math.PI / 2, Math.PI * 1.45);
        c.arc(x + s * 0.47, y - s * 0.3, s * 0.27, Math.PI * 1.1, Math.PI * 1.85);
        c.arc(x + s * 0.78, y - s * 0.2, s * 0.2, Math.PI * 1.35, Math.PI / 2);
        c.closePath();
        c.fill();
    }
    function drawSun(c, cx, cy, r) {
        const g = c.createRadialGradient(cx - r * 0.3, cy - r * 0.3, r * 0.1, cx, cy, r);
        g.addColorStop(0, "#FFE58A");
        g.addColorStop(1, "#FFB31A");
        c.fillStyle = g;
        c.beginPath();
        c.arc(cx, cy, r, 0, Math.PI * 2);
        c.fill();
    }
    function drawMoon(c, cx, cy, r) {
        const g = c.createLinearGradient(cx - r, cy - r, cx + r, cy + r);
        g.addColorStop(0, "#FFD86B");
        g.addColorStop(1, "#F5A623");
        c.fillStyle = g;
        c.beginPath();
        c.arc(cx, cy, r, Math.PI * 0.32, Math.PI * 1.68, false);
        c.arc(cx + r * 0.55, cy - r * 0.3, r * 0.78, Math.PI * 1.25, Math.PI * 0.55, true);
        c.closePath();
        c.fill();
    }

    onPaint: {
        const c = getContext("2d");
        const s = Math.min(width, height);
        c.reset();
        c.save();
        c.translate((width - s) / 2, (height - s) / 2);

        const precip = kind === "rain" || kind === "snow" || kind === "storm";
        const base = precip ? s * 0.66 : s * 0.82;

        // sun or moon behind
        if (sun || !cloud) {
            if (!cloud) {
                isDay ? drawSun(c, s / 2, s / 2, s * 0.34) : drawMoon(c, s / 2, s / 2, s * 0.36);
            } else {
                isDay ? drawSun(c, s * 0.62, s * 0.36, s * 0.24) : drawMoon(c, s * 0.62, s * 0.34, s * 0.25);
            }
        }
        // cloud(s)
        if (cloud) {
            if (bigCloud) {
                drawCloud(c, s * 0.3, base - s * 0.14, s * 0.62,
                          dark ? "#9AA5B8" : "#E4EAF2", dark ? "#7C879B" : "#C3CCD8");
            }
            const w = code === 1 ? s * 0.62 : s * 0.82;
            drawCloud(c, code === 1 ? s * 0.08 : s * 0.06, base, w,
                      dark ? "#C4CCD8" : "#FFFFFF", dark ? "#99A3B3" : "#DCE4EE");
        }
        // fog
        if (kind === "fog") {
            c.strokeStyle = "#C9D2DE";
            c.lineCap = "round";
            c.lineWidth = s * 0.07;
            for (let i = 0; i < 2; i++) {
                c.beginPath();
                c.moveTo(s * (0.18 + i * 0.1), s * (0.88 + i * 0.0));
                c.lineTo(s * (0.82 - i * 0.1), s * (0.88 + i * 0.0));
                c.stroke();
            }
        }
        // rain / snow / storm
        if (kind === "rain" || kind === "storm") {
            c.strokeStyle = "#4C9BFF";
            c.lineCap = "round";
            c.lineWidth = s * 0.07;
            const n = code === 51 || code === 61 || code === 80 ? 2 : 3;
            for (let i = 0; i < n; i++) {
                const x = s * (0.3 + i * 0.2);
                c.beginPath();
                c.moveTo(x, s * 0.76);
                c.lineTo(x - s * 0.06, s * 0.92);
                c.stroke();
            }
        }
        if (kind === "snow") {
            c.fillStyle = "#9CCBFF";
            for (let i = 0; i < 3; i++) {
                c.beginPath();
                c.arc(s * (0.3 + i * 0.2), s * (0.8 + (i % 2) * 0.1), s * 0.055, 0, Math.PI * 2);
                c.fill();
            }
        }
        if (kind === "storm") {
            c.fillStyle = "#FFC21A";
            c.beginPath();
            c.moveTo(s * 0.52, s * 0.6);
            c.lineTo(s * 0.38, s * 0.82);
            c.lineTo(s * 0.5, s * 0.82);
            c.lineTo(s * 0.44, s * 0.98);
            c.lineTo(s * 0.64, s * 0.74);
            c.lineTo(s * 0.52, s * 0.74);
            c.lineTo(s * 0.6, s * 0.6);
            c.closePath();
            c.fill();
        }
        c.restore();
    }
}

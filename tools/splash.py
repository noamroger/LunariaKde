#!/usr/bin/env python3
"""Generates the Lunaria splash screen (the animation shown while the desktop
loads, KSplash) inside both global themes:

  look-and-feel/org.lunaria.desktop/contents/splash/        light
  look-and-feel/org.lunaria.desktop.dark/contents/splash/   dark

The look follows the LunariaOS start animation: a pale blue sky (deep navy in
dark mode) with thin light arcs, a glowing blue orb in the middle that
carries the Lunaria mark (crescent + four-point star), and a thin progress
pill under it. Original drawings.

This script writes Splash.qml and the SVG sources of the pictures
(tools/splash-src/); tools/render-splash.sh turns them into PNG files.

Usage: python3 tools/splash.py && tools/render-splash.sh
"""
import math
import os

from lunaria.tokens import PALETTES

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "tools", "splash-src")
PACKAGES = {"light": "org.lunaria.desktop", "dark": "org.lunaria.desktop.dark"}

W, H = 2560, 1440
# progress pill: the accent, a little lighter on the dark sky
ACCENT = {"light": PALETTES["light"]["accent"], "dark": PALETTES["dark"]["hover"]}


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as f:
        f.write(text)


def background(dark):
    if dark:
        base = "#02050C"
        blobs = [(1280, 680, 760, "#0B2C8F", 0.75, 200), (1280, 1750, 1000, "#0A3BD0", 0.45, 200),
                 (2600, -100, 700, "#0B2C7A", 0.45, 180), (-50, 1500, 700, "#0B2C7A", 0.4, 180),
                 (1280, 690, 300, "#2F7BFF", 0.25, 140)]
        line = "#8EC5FF"
        line_op = (0.28, 0.18, 0.12)
    else:
        base = "#EAF4FF"
        blobs = [(0, 0, 900, "#D3E8FE", 0.9, 180), (2560, 0, 900, "#C4E0FD", 0.95, 180),
                 (0, 1440, 900, "#BBDAFB", 0.9, 180), (2560, 1440, 900, "#B3D6FB", 0.9, 180),
                 (1280, 690, 820, "#FFFFFF", 0.9, 200)]
        line = "#FFFFFF"
        line_op = (0.95, 0.8, 0.6)
    body = [f'<rect width="{W}" height="{H}" fill="{base}"/>']
    for x, y, r, c, op, b in blobs:
        body.append(f'<circle cx="{x}" cy="{y}" r="{r}" fill="{c}" opacity="{op}" filter="url(#b{b})"/>')
    # thin arcs crossing the screen, as on the LunariaOS start animation
    body.append(f'<path d="M-100 1010 C 600 860, 1500 760, 2700 330" fill="none" stroke="{line}" stroke-opacity="{line_op[0]}" stroke-width="3" filter="url(#b2)"/>')
    body.append(f'<path d="M1650 1550 C 1800 1000, 2150 520, 2700 150" fill="none" stroke="{line}" stroke-opacity="{line_op[1]}" stroke-width="2.5" filter="url(#b2)"/>')
    body.append(f'<path d="M-100 380 C 500 300, 900 330, 1200 420" fill="none" stroke="{line}" stroke-opacity="{line_op[2]}" stroke-width="2" filter="url(#b2)"/>')
    filters = "".join(f'<filter id="b{b}" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="{b}"/></filter>'
                      for b in (2, 140, 180, 200))
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">'
            f'<defs>{filters}</defs>\n' + "\n".join(body) + "\n</svg>\n")


def orb(dark):
    """The blue orb, 640 px with room for its glow."""
    glow_op = 0.55 if dark else 0.45
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="640" height="640" viewBox="0 0 640 640">
<defs>
<filter id="glow" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="46"/></filter>
<filter id="soft" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="10"/></filter>
<radialGradient id="disc" cx="0.36" cy="0.28" r="0.85">
<stop offset="0" stop-color="#9BE0FF"/><stop offset="0.35" stop-color="#3FA0FF"/><stop offset="0.75" stop-color="#1F6BFF"/><stop offset="1" stop-color="#1243C9"/></radialGradient>
<linearGradient id="beam" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#FFFFFF" stop-opacity="0"/><stop offset="0.5" stop-color="#FFFFFF" stop-opacity="0.9"/><stop offset="1" stop-color="#FFFFFF" stop-opacity="0"/></linearGradient>
<clipPath id="in"><circle cx="320" cy="320" r="170"/></clipPath>
</defs>
<circle cx="320" cy="335" r="185" fill="#1F6BFF" opacity="{glow_op}" filter="url(#glow)"/>
<circle cx="320" cy="320" r="170" fill="url(#disc)"/>
<g clip-path="url(#in)">
<path d="M520 90 L560 90 L200 600 L120 600 Z" fill="url(#beam)" opacity="0.22" filter="url(#soft)"/>
<path d="M120 360 C 220 300, 380 230, 560 120" fill="none" stroke="#FFFFFF" stroke-opacity="0.55" stroke-width="2.5"/>
<path d="M250 520 C 300 420, 380 330, 520 230" fill="none" stroke="#FFFFFF" stroke-opacity="0.35" stroke-width="2"/>
</g>
<circle cx="320" cy="320" r="168.5" fill="none" stroke="#FFFFFF" stroke-opacity="0.45" stroke-width="3"/>
</svg>
'''


def crescent_d(cx, cy, r, cx2, cy2, r2):
    d = math.hypot(cx2 - cx, cy2 - cy)
    a = (r * r - r2 * r2 + d * d) / (2 * d)
    h = math.sqrt(max(r * r - a * a, 0))
    ux, uy = (cx2 - cx) / d, (cy2 - cy) / d
    px, py = cx + a * ux, cy + a * uy
    p1 = (px - h * uy, py + h * ux)
    p2 = (px + h * uy, py - h * ux)
    return (f"M{p1[0]:.2f} {p1[1]:.2f} A{r} {r} 0 1 1 {p2[0]:.2f} {p2[1]:.2f} "
            f"A{r2} {r2} 0 0 0 {p1[0]:.2f} {p1[1]:.2f} Z")


def crescent():
    # same proportions as the "sparkle" launcher logo, on a 256 px canvas
    s = 256 / 64
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256">'
            f'<path d="{crescent_d(30 * s, 32 * s, 22 * s, 44 * s, 28 * s, 16 * s)}" fill="#FFFFFF"/></svg>\n')


def star():
    c, r, k = 128, 120, 120 * 0.13
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256">'
            f'<path d="M{c} {c - r} C{c + k} {c - k} {c + k} {c - k} {c + r} {c} C{c + k} {c + k} {c + k} {c + k} {c} {c + r} '
            f'C{c - k} {c + k} {c - k} {c + k} {c - r} {c} C{c - k} {c - k} {c - k} {c - k} {c} {c - r} Z" fill="#FFFFFF"/></svg>\n')


QML = r'''/*
    Lunaria splash screen (shown while the desktop loads).
    Generated by tools/splash.py: edit that file, not this one.

    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick

Rectangle {
    id: root

    // ksplash sets "stage" from 1 to 6 as the session starts
    property int stage
    readonly property bool dark: __DARK__
    readonly property color accent: "__ACCENT__"
    // 1 at 1080p, scales with the screen
    readonly property real u: Math.max(0.5, Math.min(width / 1920, height / 1080))

    color: dark ? "#030812" : "#EAF4FF"

    onStageChanged: {
        if (stage >= 6) {
            outro.start();
        }
    }

    Image {
        id: sky
        anchors.fill: parent
        source: "images/background.jpg"
        fillMode: Image.PreserveAspectCrop
        smooth: true
    }

    Item {
        id: content
        anchors.fill: parent

        Item {
            id: hero
            width: 270 * root.u
            height: width
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -30 * root.u
            opacity: 0
            scale: 0.6

            // the orb picture is 640 px for a 340 px disc: keep that ratio
            Image {
                id: orb
                anchors.centerIn: parent
                width: parent.width * 640 / 340
                height: width
                source: "images/orb.png"
                smooth: true
                mipmap: true

                SequentialAnimation on scale {
                    loops: Animation.Infinite
                    NumberAnimation { from: 1; to: 1.045; duration: 1600; easing.type: Easing.InOutSine }
                    NumberAnimation { from: 1.045; to: 1; duration: 1600; easing.type: Easing.InOutSine }
                }
            }

            Image {
                id: crescent
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: -4 * root.u
                width: parent.width * 0.62
                height: width
                source: "images/crescent.png"
                smooth: true
                mipmap: true
            }

            Image {
                id: star
                // the star sits in the opening of the crescent (as in the logo)
                x: crescent.x + crescent.width * 44 / 64 - width / 2
                y: crescent.y + crescent.height * 30.5 / 64 - height / 2
                width: crescent.width * 0.29
                height: width
                source: "images/star.png"
                smooth: true
                mipmap: true

                SequentialAnimation on scale {
                    loops: Animation.Infinite
                    NumberAnimation { from: 1; to: 0.72; duration: 900; easing.type: Easing.InOutSine }
                    NumberAnimation { from: 0.72; to: 1; duration: 900; easing.type: Easing.InOutSine }
                }
                RotationAnimation on rotation {
                    loops: Animation.Infinite
                    from: 0; to: 90
                    duration: 1800
                    easing.type: Easing.InOutSine
                }
            }
        }

        // thin progress pill under the orb
        Rectangle {
            id: track
            width: 180 * root.u
            height: Math.max(4, 5 * root.u)
            radius: height / 2
            anchors.horizontalCenter: parent.horizontalCenter
            y: hero.y + hero.height + 96 * root.u
            color: root.dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0.05, 0.1, 0.14, 0.12)
            opacity: 0

            Rectangle {
                height: parent.height
                radius: parent.radius
                color: root.accent
                width: parent.width * Math.min(1, Math.max(0.1, root.stage / 6))
                Behavior on width { NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }
            }
        }
    }

    // the orb rises and grows in, then the progress pill fades in
    SequentialAnimation {
        running: true
        ParallelAnimation {
            NumberAnimation { target: hero; property: "opacity"; from: 0; to: 1; duration: 700; easing.type: Easing.OutCubic }
            NumberAnimation { target: hero; property: "scale"; from: 0.6; to: 1; duration: 1100; easing.type: Easing.OutBack; easing.overshoot: 1.6 }
            NumberAnimation { target: hero; property: "anchors.verticalCenterOffset"; from: 30 * root.u; to: -30 * root.u; duration: 1100; easing.type: Easing.OutCubic }
        }
        NumberAnimation { target: track; property: "opacity"; from: 0; to: 1; duration: 500; easing.type: Easing.OutCubic }
    }

    // the desktop is ready: the orb swells and everything fades into it
    ParallelAnimation {
        id: outro
        NumberAnimation { target: hero; property: "scale"; to: 1.35; duration: 600; easing.type: Easing.InCubic }
        NumberAnimation { target: content; property: "opacity"; to: 0; duration: 600; easing.type: Easing.InCubic }
    }
}
'''


def main():
    for variant, pkg in PACKAGES.items():
        dark = variant == "dark"
        write(os.path.join(ROOT, "look-and-feel", pkg, "contents", "splash", "Splash.qml"),
              QML.replace("__DARK__", "true" if dark else "false").replace("__ACCENT__", ACCENT[variant]))
        write(os.path.join(SRC, variant, "background.svg"), background(dark))
        write(os.path.join(SRC, variant, "orb.svg"), orb(dark))
        write(os.path.join(SRC, variant, "crescent.svg"), crescent())
        write(os.path.join(SRC, variant, "star.svg"), star())
    print("splash: Splash.qml written, run tools/render-splash.sh for the pictures")


if __name__ == "__main__":
    main()

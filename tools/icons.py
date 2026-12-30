#!/usr/bin/env python3
"""Generates the Lunaria icon theme (icon-theme/Lunaria/).

Original drawings in the spirit of the LunariaOS screenshots: free-form,
glossy, softly lit objects (no common tile behind them), blue folders,
white document pages with a coloured emblem.

Only plain SVG features are used (paths, linear/radial gradients, opacity),
no filters, masks or text, so Qt's SVG renderer draws them exactly.

Every icon is one SVG file; the other names it answers to (KDE, GNOME and
freedesktop names, application ids) are relative symlinks to it.

Usage: python3 tools/icons.py
"""
import math
import os
import shutil

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "icon-theme", "Lunaria")

CONTEXTS = {
    "apps": "Applications",
    "places": "Places",
    "mimetypes": "MimeTypes",
    "devices": "Devices",
    "status": "Status",
}

ICONS = {}   # (context, name) -> svg text
ALIASES = {}  # (context, name) -> [alias names]


# ------------------------------------------------------------ helpers
class G:
    """Collects gradient definitions for one icon."""

    def __init__(self):
        self.defs = []
        self.n = 0

    def lin(self, *stops, x1=0, y1=0, x2=0, y2=1):
        self.n += 1
        gid = f"g{self.n}"
        s = "".join(self._stop(st) for st in stops)
        self.defs.append(f'<linearGradient id="{gid}" x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}">{s}</linearGradient>')
        return f"url(#{gid})"

    def rad(self, *stops, cx=0.5, cy=0.5, r=0.5, fx=None, fy=None):
        self.n += 1
        gid = f"g{self.n}"
        s = "".join(self._stop(st) for st in stops)
        f = ""
        if fx is not None:
            f = f' fx="{fx}" fy="{fy}"'
        self.defs.append(f'<radialGradient id="{gid}" cx="{cx}" cy="{cy}" r="{r}"{f}>{s}</radialGradient>')
        return f"url(#{gid})"

    @staticmethod
    def _stop(st):
        off, col = st[0], st[1]
        op = st[2] if len(st) > 2 else 1
        o = f' stop-opacity="{op}"' if op != 1 else ""
        return f'<stop offset="{off}" stop-color="{col}"{o}/>'


def svg(g, body):
    return ('<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128">\n'
            f'<defs>{"".join(g.defs)}</defs>\n{body}\n</svg>\n')


def shadow(g, cx=64, cy=116, rx=46, ry=7, op=0.28):
    fill = g.rad((0, "#000000", op), (1, "#000000", 0))
    return f'<ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" fill="{fill}"/>'


def rrect(x, y, w, h, r, fill, extra=""):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{fill}"{extra}/>'


def glyph(paths, cx, cy, size, color, width=2.2, opacity=1.0, fill="none"):
    """Draws 24x24 stroke glyph paths centred on (cx, cy), `size` px wide."""
    s = size / 24
    return (f'<g transform="translate({cx - size / 2:.2f} {cy - size / 2:.2f}) scale({s:.4f})" '
            f'fill="{fill}" stroke="{color}" stroke-width="{width}" stroke-linecap="round" '
            f'stroke-linejoin="round" opacity="{opacity}">{paths}</g>')


def add(context, name, text, *aliases):
    ICONS[(context, name)] = text
    ALIASES[(context, name)] = list(aliases)


# 24x24 line glyphs (used on folders, pages and a few apps)
GL = {
    "home": '<path d="M4 11 L12 4 L20 11"/><path d="M6.5 9.5 V19 H17.5 V9.5"/><path d="M10 19 V14 H14 V19"/>',
    "desktop": '<rect x="3.5" y="4.5" width="17" height="11.5" rx="2"/><path d="M9 20 H15"/><path d="M12 16 V20"/>',
    "documents": '<path d="M7 3.5 H14 L18.5 8 V20.5 H7 Z"/><path d="M14 3.5 V8 H18.5"/><path d="M9.5 12.5 H16"/><path d="M9.5 16 H16"/>',
    "download": '<path d="M12 4 V15"/><path d="M7.5 10.5 L12 15 L16.5 10.5"/><path d="M5 19.5 H19"/>',
    "music": '<circle cx="8.5" cy="17" r="3"/><path d="M11.5 17 V4.5 L18.5 6.5"/><path d="M11.5 9 L18.5 11"/><path d="M18.5 6.5 V11"/>',
    "pictures": '<rect x="3.5" y="4.5" width="17" height="15" rx="2.5"/><circle cx="9" cy="9.5" r="1.7"/><path d="M4 17.5 L9.5 12.5 L13.5 16 L16 13.5 L20 17"/>',
    "videos": '<rect x="3.5" y="5" width="17" height="14" rx="3"/><path d="M10 9 L15 12 L10 15 Z"/>',
    "templates": '<rect x="4" y="4" width="7" height="7" rx="1.5"/><rect x="13" y="4" width="7" height="7" rx="1.5"/><rect x="4" y="13" width="7" height="7" rx="1.5"/><rect x="13" y="13" width="7" height="7" rx="1.5"/>',
    "public": '<circle cx="9" cy="8.5" r="3"/><path d="M3.5 19 C4 15 6 13.5 9 13.5 C12 13.5 14 15 14.5 19"/><circle cx="16.5" cy="9" r="2.4"/><path d="M15.5 13.6 C18.5 13.4 20.2 15 20.5 18.5"/>',
    "network": '<circle cx="12" cy="12" r="8.5"/><path d="M3.5 12 H20.5"/><path d="M12 3.5 C9 7 9 17 12 20.5"/><path d="M12 3.5 C15 7 15 17 12 20.5"/>',
    "code": '<path d="M8.5 7.5 L4 12 L8.5 16.5"/><path d="M15.5 7.5 L20 12 L15.5 16.5"/><path d="M13.5 5 L10.5 19"/>',
    "recent": '<circle cx="12" cy="12" r="8.5"/><path d="M12 7.5 V12 L15 14"/>',
    "cloud": '<path d="M7 18.5 H17 A4 4 0 0 0 17.5 10.5 A5.5 5.5 0 0 0 7 9.5 A4.5 4.5 0 0 0 7 18.5 Z"/>',
    "games": '<path d="M7 8 H17 C19.5 8 21 10.5 20.5 14 C20 17.5 17.5 18 16 16 L15 15 H9 L8 16 C6.5 18 4 17.5 3.5 14 C3 10.5 4.5 8 7 8 Z"/><path d="M8 11 V14"/><path d="M6.5 12.5 H9.5"/><path d="M15.5 12 H15.6"/><path d="M17.5 13.5 H17.6"/>',
    "lines": '<path d="M5 6.5 H19"/><path d="M5 10.5 H19"/><path d="M5 14.5 H19"/><path d="M5 18.5 H13"/>',
    "play": '<path d="M8.5 6 L18 12 L8.5 18 Z"/>',
    "note": '<circle cx="8.5" cy="17" r="3.2"/><path d="M11.7 17 V4.5 C14 6 16 6.5 18.5 7"/>',
    "box": '<path d="M12 3.5 L20 7.5 V16.5 L12 20.5 L4 16.5 V7.5 Z"/><path d="M4 7.5 L12 11.5 L20 7.5"/><path d="M12 11.5 V20.5"/>',
    "grid": '<rect x="4" y="4" width="16" height="16" rx="2.5"/><path d="M4 9.5 H20"/><path d="M4 14.8 H20"/><path d="M10 4 V20"/>',
    "slides": '<rect x="3.5" y="5" width="17" height="11.5" rx="2"/><path d="M12 16.5 V20"/><path d="M8.5 20 H15.5"/><path d="M7.5 12.5 L10.5 9.5 L13 11.5 L16.5 8"/>',
    "text": '<path d="M5 7 H19"/><path d="M5 11 H19"/><path d="M5 15 H15"/>',
    "font": '<path d="M4 19 L9.5 5 L15 19"/><path d="M6 14 H13"/><path d="M17.5 19 V12.5"/><circle cx="17.5" cy="15.8" r="2.7"/>',
    "disc": '<circle cx="12" cy="12" r="8.5"/><circle cx="12" cy="12" r="2.5"/>',
    "star": '<path d="M12 4 L14.3 9.2 L20 9.7 L15.7 13.4 L17 19 L12 16 L7 19 L8.3 13.4 L4 9.7 L9.7 9.2 Z"/>',
    "git": '<circle cx="7" cy="6" r="2"/><circle cx="7" cy="18" r="2"/><circle cx="17" cy="9" r="2"/><path d="M7 8 V16"/><path d="M17 11 C17 14 13 14 8.5 16.5"/>',
}


# ------------------------------------------------------------ folders
FOLDER_COLORS = {
    # back top, back bottom, front top, front bottom, glyph
    "blue": ("#3C93FF", "#1C63E0", "#79C3FF", "#2F86FF", "#1D5FD1"),
}


def folder(glyph_name=None, open_=False, color="blue"):
    bt, bb, ft, fb, gc = FOLDER_COLORS[color]
    g = G()
    back = g.lin((0, bt), (1, bb))
    front = g.lin((0, ft), (0.55, "#4FA2FF"), (1, fb))
    paper = g.lin((0, "#FFFFFF"), (1, "#E3ECF8"))
    rim = g.lin((0, "#FFFFFF", 0.75), (0.25, "#FFFFFF", 0.0))
    body = [shadow(g, cy=112, rx=50, ry=6, op=0.30)]
    body.append(f'<path d="M12 30 Q12 21 21 21 H49 Q53 21 56 24 L61 29 H107 Q116 29 116 38 V98 Q116 106 108 106 H20 Q12 106 12 98 Z" fill="{back}"/>')
    body.append(rrect(19, 35, 90, 52, 5, paper))
    if open_:
        body.append(f'<path d="M14 52 Q15 46 21 46 H112 Q119 46 117.5 53 L110 99 Q109 106 102 106 H22 Q15 106 14.5 99 Z" fill="{front}"/>')
        body.append(f'<path d="M14 52 Q15 46 21 46 H112 Q119 46 117.5 53" fill="none" stroke="{rim}" stroke-width="2"/>')
    else:
        body.append(rrect(10, 45, 108, 61, 9, front))
        body.append(f'<rect x="11" y="46" width="106" height="59" rx="8" fill="none" stroke="{rim}" stroke-width="2"/>')
        body.append(f'<path d="M19 105 H109" stroke="#174FB8" stroke-opacity="0.35" stroke-width="2" stroke-linecap="round"/>')
    if glyph_name:
        body.append(glyph(GL[glyph_name], 64, 78.5, 36, "#FFFFFF", width=2.6, opacity=0.35))
        body.append(glyph(GL[glyph_name], 64, 77, 36, gc, width=2.6, opacity=0.9))
    return svg(g, "\n".join(body))


# ------------------------------------------------------------ document pages
def page(emblem=None, color="#4781FF", color2=None, lines=False, art=None):
    g = G()
    paper = g.lin((0, "#FFFFFF"), (1, "#EDF1F6"))
    fold = g.lin((0, "#E9EEF5"), (1, "#C9D3DF"), x1=0, y1=1, x2=1, y2=0)
    b = [shadow(g, cy=118, rx=38, ry=5, op=0.25)]
    b.append('<path d="M31 8 H78 L104 34 V110 Q104 118 96 118 H31 Q23 118 23 110 V16 Q23 8 31 8 Z" fill="#000000" fill-opacity="0.06" transform="translate(0 1.5)"/>')
    b.append(f'<path d="M31 8 H78 L104 34 V110 Q104 118 96 118 H31 Q23 118 23 110 V16 Q23 8 31 8 Z" fill="{paper}" stroke="#000000" stroke-opacity="0.08"/>')
    b.append(f'<path d="M78 8 V27 Q78 34 85 34 H104 Z" fill="{fold}"/>')
    if lines:
        for i, y in enumerate((48, 58, 68, 78, 88)):
            w = 54 if i < 4 else 34
            b.append(f'<path d="M36 {y} H{36 + w}" stroke="#AEB8C6" stroke-width="4" stroke-linecap="round"/>')
    if art:
        b.append(art(g))
    if emblem:
        c1 = color
        c2 = color2 or color
        fill = g.lin((0, c1), (1, c2))
        b.append(rrect(39, 54, 50, 50, 14, fill))
        b.append(f'<rect x="40" y="55" width="48" height="48" rx="13" fill="none" stroke="#FFFFFF" stroke-opacity="0.35" stroke-width="1.5"/>')
        b.append(glyph(GL[emblem], 64, 79, 30, "#FFFFFF", width=2.4))
    return svg(g, "\n".join(b))


def picture_art(g):
    sky = g.lin((0, "#8FD3FF"), (1, "#3C8EF5"))
    return (rrect(34, 44, 60, 52, 8, sky) +
            '<circle cx="50" cy="60" r="7" fill="#FFFFFF" fill-opacity="0.95"/>'
            '<path d="M34 86 L54 68 L68 80 L76 73 L94 88 V88 Q94 96 86 96 H42 Q34 96 34 88 Z" fill="#FFFFFF" fill-opacity="0.9"/>')


# ------------------------------------------------------------ app icons
def gear_path(cx, cy, r_out, r_in, teeth, top_frac=0.32, bot_frac=0.5):
    pts = []
    step = 2 * math.pi / teeth
    for i in range(teeth):
        a = i * step - math.pi / 2
        for frac, r in ((-bot_frac / 2, r_in), (-top_frac / 2, r_out), (top_frac / 2, r_out), (bot_frac / 2, r_in)):
            t = a + frac * step
            pts.append((cx + r * math.cos(t), cy + r * math.sin(t)))
    d = "M" + " L".join(f"{x:.2f} {y:.2f}" for x, y in pts) + " Z"
    return d


def app_settings():
    g = G()
    metal = g.lin((0, "#F1F3F6"), (0.5, "#B9C0C9"), (1, "#7E8692"))
    inner = g.lin((0, "#5C636E"), (1, "#2F343C"))
    hole = g.lin((0, "#1E2228"), (1, "#3A4049"))
    b = [shadow(g, cy=117, rx=42, ry=6)]
    b.append(f'<path d="{gear_path(64, 62, 52, 42, 10)}" fill="{metal}" stroke="#5E6672" stroke-opacity="0.5" stroke-width="1.2" stroke-linejoin="round"/>')
    b.append(f'<circle cx="64" cy="62" r="31" fill="{inner}"/>')
    b.append(f'<circle cx="64" cy="62" r="25" fill="{metal}"/>')
    b.append(f'<circle cx="64" cy="62" r="13" fill="{hole}"/>')
    b.append('<path d="M45 47 A25 25 0 0 1 83 47" fill="none" stroke="#FFFFFF" stroke-opacity="0.6" stroke-width="2" stroke-linecap="round"/>')
    return svg(g, "\n".join(b))


def app_terminal():
    g = G()
    rim = g.lin((0, "#6B7280"), (1, "#2A2F38"))
    screen = g.lin((0, "#1B1636"), (1, "#0B0A1A"))
    shine = g.lin((0, "#FFFFFF", 0.10), (0.5, "#FFFFFF", 0))
    b = [shadow(g, cy=118)]
    b.append(rrect(12, 12, 104, 104, 26, rim))
    b.append(rrect(17, 17, 94, 94, 21, screen))
    b.append(rrect(17, 17, 94, 47, 21, shine))
    b.append('<path d="M36 46 L48 55 L36 64" fill="none" stroke="#DCE4FF" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/>')
    b.append('<path d="M55 66 H74" stroke="#DCE4FF" stroke-width="6" stroke-linecap="round"/>')
    return svg(g, "\n".join(b))


def app_calculator():
    g = G()
    body = g.lin((0, "#FBF7F0"), (1, "#D6CDBE"))
    disp = g.lin((0, "#A3DB98"), (1, "#69B565"))
    key = g.lin((0, "#4A4F58"), (1, "#2B2F36"))
    orange = g.lin((0, "#FFA347"), (1, "#F26B0F"))
    b = [shadow(g, cy=119, rx=40)]
    b.append(rrect(24, 8, 80, 110, 16, body))
    b.append('<rect x="25" y="9" width="78" height="108" rx="15" fill="none" stroke="#FFFFFF" stroke-opacity="0.8" stroke-width="1.5"/>')
    b.append(rrect(33, 18, 62, 26, 6, disp))
    b.append('<rect x="33" y="18" width="62" height="26" rx="6" fill="none" stroke="#3E7C3B" stroke-opacity="0.35" stroke-width="1.5"/>')
    xs, ys = (42, 58, 74), (58, 74, 90, 106)
    for y in ys:
        for x in xs:
            b.append(f'<circle cx="{x}" cy="{y}" r="6.2" fill="{key}"/>')
    b.append(rrect(83.5, 51.5, 13, 61, 6.5, orange))
    return svg(g, "\n".join(b))


def app_clock():
    g = G()
    rim = g.lin((0, "#6D737C"), (1, "#2B2F36"))
    face = g.lin((0, "#FFFFFF"), (1, "#E9EDF2"))
    b = [shadow(g, cy=118, rx=42)]
    b.append(f'<circle cx="64" cy="62" r="53" fill="{rim}"/>')
    b.append(f'<circle cx="64" cy="62" r="46" fill="{face}"/>')
    for i in range(12):
        a = i * math.pi / 6
        r1, r2 = (36, 42) if i % 3 == 0 else (39, 42)
        x1, y1 = 64 + r1 * math.sin(a), 62 - r1 * math.cos(a)
        x2, y2 = 64 + r2 * math.sin(a), 62 - r2 * math.cos(a)
        w = 3 if i % 3 == 0 else 2
        b.append(f'<path d="M{x1:.1f} {y1:.1f} L{x2:.1f} {y2:.1f}" stroke="#8C939D" stroke-width="{w}" stroke-linecap="round"/>')
    b.append('<path d="M64 62 L48 40" stroke="#22262C" stroke-width="5" stroke-linecap="round"/>')
    b.append('<path d="M64 62 L86 34" stroke="#22262C" stroke-width="3.5" stroke-linecap="round"/>')
    b.append('<path d="M70 72 L50 47" stroke="#FF3D7F" stroke-width="2" stroke-linecap="round"/>')
    b.append('<circle cx="64" cy="62" r="4" fill="#FF3D7F"/>')
    return svg(g, "\n".join(b))


def app_music():
    g = G()
    pink = g.lin((0, "#FF6A9E"), (1, "#E3125A"), x1=0, y1=0, x2=1, y2=1)
    b = [shadow(g, cx=58, cy=118, rx=36, op=0.22)]
    b.append(f'<circle cx="46" cy="88" r="17" fill="none" stroke="{pink}" stroke-width="12"/>')
    b.append(f'<path d="M63 88 V18 C70 30 84 30 96 40" fill="none" stroke="{pink}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>')
    return svg(g, "\n".join(b))


def app_photos():
    g = G()
    sky = g.lin((0, "#9ADCFF"), (1, "#2F86F5"))
    hill = g.lin((0, "#FFFFFF"), (1, "#D5ECFF"))
    b = [shadow(g, cy=118, rx=44)]
    b.append('<g transform="rotate(-9 64 64)">' + rrect(22, 18, 84, 90, 9, "#FFFFFF", ' stroke="#000000" stroke-opacity="0.10"') + rrect(28, 24, 72, 64, 5, "#C9DCF2") + '</g>')
    b.append(rrect(22, 20, 84, 92, 9, "#FFFFFF", ' stroke="#000000" stroke-opacity="0.12"'))
    b.append(rrect(28, 26, 72, 66, 5, sky))
    b.append('<circle cx="48" cy="44" r="8" fill="#FFFFFF"/>')
    b.append(f'<path d="M28 80 L52 58 L68 72 L78 64 L100 82 V87 Q100 92 95 92 H33 Q28 92 28 87 Z" fill="{hill}"/>')
    return svg(g, "\n".join(b))


def app_notes():
    g = G()
    paper = g.lin((0, "#FFFBEF"), (1, "#F3E6C4"))
    head = g.lin((0, "#FFD95C"), (1, "#F2B200"))
    b = [shadow(g, cy=119, rx=40)]
    b.append(rrect(24, 10, 80, 108, 12, paper))
    b.append('<path d="M24 22 Q24 10 36 10 H92 Q104 10 104 22 V34 H24 Z" fill="' + head + '"/>')
    b.append('<path d="M24 34 H104" stroke="#C79100" stroke-opacity="0.45" stroke-width="2"/>')
    for y in (50, 62, 74, 86, 98):
        b.append(f'<path d="M34 {y} H94" stroke="#D9C79B" stroke-width="2.5" stroke-linecap="round"/>')
    b.append('<rect x="24.75" y="10.75" width="78.5" height="106.5" rx="11.5" fill="none" stroke="#000000" stroke-opacity="0.08" stroke-width="1.5"/>')
    return svg(g, "\n".join(b))


def app_weather():
    g = G()
    sun = g.lin((0, "#FFE27A"), (1, "#FF9F1C"), x1=0, y1=0, x2=1, y2=1)
    cloud = g.lin((0, "#FFFFFF"), (1, "#C8D7E8"))
    b = [shadow(g, cy=112, rx=46)]
    b.append(f'<circle cx="78" cy="44" r="26" fill="{sun}"/>')
    b.append(f'<path d="M30 104 H92 A20 20 0 0 0 95 64 A28 28 0 0 0 43 58 A23 23 0 0 0 30 104 Z" fill="{cloud}"/>')
    b.append('<path d="M43 58 A28 28 0 0 1 95 64" fill="none" stroke="#FFFFFF" stroke-width="2"/>')
    return svg(g, "\n".join(b))


def app_browser():
    g = G()
    disc = g.lin((0, "#58C0FF"), (1, "#1559E0"))
    b = [shadow(g, cy=118, rx=42)]
    b.append(f'<circle cx="64" cy="62" r="52" fill="{disc}"/>')
    b.append('<circle cx="64" cy="62" r="44" fill="none" stroke="#FFFFFF" stroke-opacity="0.35" stroke-width="1.5"/>')
    for i in range(24):
        a = i * math.pi / 12
        r1 = 37 if i % 6 == 0 else 40
        b.append(f'<path d="M{64 + r1 * math.sin(a):.1f} {62 - r1 * math.cos(a):.1f} L{64 + 43 * math.sin(a):.1f} {62 - 43 * math.cos(a):.1f}" stroke="#FFFFFF" stroke-opacity="0.7" stroke-width="1.6"/>')
    b.append('<g transform="rotate(40 64 62)"><path d="M64 26 L72 62 H56 Z" fill="#FF4D5E"/><path d="M64 98 L72 62 H56 Z" fill="#FFFFFF"/></g>')
    b.append('<circle cx="64" cy="62" r="4" fill="#1F2A44"/>')
    return svg(g, "\n".join(b))


def app_mail():
    g = G()
    env = g.lin((0, "#6CC0FF"), (1, "#1E66EE"))
    b = [shadow(g, cy=112, rx=48)]
    b.append(rrect(12, 26, 104, 78, 14, env))
    b.append('<path d="M18 34 L64 70 L110 34" fill="none" stroke="#FFFFFF" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/>')
    b.append('<rect x="13" y="27" width="102" height="76" rx="13" fill="none" stroke="#FFFFFF" stroke-opacity="0.35" stroke-width="1.5"/>')
    return svg(g, "\n".join(b))


def app_calendar():
    g = G()
    card = g.lin((0, "#FFFFFF"), (1, "#E8EDF3"))
    head = g.lin((0, "#FF6B6F"), (1, "#E3343A"))
    b = [shadow(g, cy=119, rx=44)]
    b.append(rrect(16, 16, 96, 98, 18, card, ' stroke="#000000" stroke-opacity="0.08"'))
    b.append(f'<path d="M16 34 Q16 16 34 16 H94 Q112 16 112 34 V42 H16 Z" fill="{head}"/>')
    for x in (42, 86):
        b.append(f'<rect x="{x - 3}" y="8" width="6" height="16" rx="3" fill="#5B616B"/>')
    for r in range(4):
        for c in range(5):
            x, y = 30 + c * 17, 54 + r * 14
            fill = "#4781FF" if (r, c) == (1, 2) else "#B7C0CC"
            size = 9
            b.append(f'<rect x="{x - size / 2}" y="{y - size / 2}" width="{size}" height="{size}" rx="3" fill="{fill}"/>')
    return svg(g, "\n".join(b))


def app_store():
    """Shopping bag with a down arrow (as the LunariaOS package installer)."""
    g = G()
    bag = g.lin((0, "#E4F3FF"), (1, "#5FA8FF"))
    handle = g.lin((0, "#4DB0FF"), (1, "#1F6FEB"))
    arrow = g.lin((0, "#BFE0FF"), (1, "#4C93F7"))
    b = [shadow(g, cy=119, rx=44)]
    b.append(f'<path d="M40 50 V40 A24 24 0 0 1 88 40 V50" fill="none" stroke="{handle}" stroke-width="9" stroke-linecap="round"/>')
    b.append(rrect(18, 44, 92, 72, 16, bag))
    for i in range(1, 9):
        b.append(f'<path d="M{18 + i * 10.2:.1f} 46 V114" stroke="#FFFFFF" stroke-opacity="0.22" stroke-width="1"/>')
    for i in range(1, 7):
        b.append(f'<path d="M20 {44 + i * 10.3:.1f} H108" stroke="#FFFFFF" stroke-opacity="0.22" stroke-width="1"/>')
    b.append('<rect x="19" y="45" width="90" height="70" rx="15" fill="none" stroke="#FFFFFF" stroke-opacity="0.7" stroke-width="1.5"/>')
    b.append(f'<path d="M57 58 H71 V80 H82 L64 100 L46 80 H57 Z" fill="{arrow}" stroke="#1F63D8" stroke-width="2.5" stroke-linejoin="round"/>')
    return svg(g, "\n".join(b))


def box_body(g, dx=0, dy=0, s=1.0):
    top = g.lin((0, "#F2C894"), (1, "#E1AE72"))
    left = g.lin((0, "#D39A5E"), (1, "#B57A40"))
    right = g.lin((0, "#B47A41"), (1, "#8E5A2B"))
    tr = f' transform="translate({dx} {dy}) scale({s})"' if (dx or dy or s != 1) else ""
    return (f'<g{tr}>'
            f'<path d="M64 14 L112 36 L64 58 L16 36 Z" fill="{top}"/>'
            f'<path d="M16 36 L64 58 V114 L16 92 Z" fill="{left}"/>'
            f'<path d="M112 36 L64 58 V114 L112 92 Z" fill="{right}"/>'
            '<path d="M40 25 L88 47 V64 L78 60 V51 L30 29 Z" fill="#F7E3C0"/>'
            '<path d="M88 47 V64 L78 60 V51 Z" fill="#E2C18E"/>'
            '</g>')


def app_archive():
    g = G()
    return svg(g, shadow(g, cy=117, rx=44) + box_body(g))


def app_monitor():
    g = G()
    rim = g.lin((0, "#5A6270"), (1, "#252A33"))
    scr = g.lin((0, "#18212D"), (1, "#0C1118"))
    line = g.lin((0, "#7CF2B4"), (1, "#22C576"), x1=0, y1=0, x2=1, y2=0)
    b = [shadow(g, cy=118)]
    b.append(rrect(12, 14, 104, 100, 24, rim))
    b.append(rrect(17, 19, 94, 90, 19, scr))
    for y in (42, 64, 86):
        b.append(f'<path d="M26 {y} H102" stroke="#FFFFFF" stroke-opacity="0.07" stroke-width="1.5"/>')
    b.append(f'<path d="M24 80 L38 74 L48 84 L60 50 L72 88 L82 62 L90 70 L104 46" fill="none" stroke="{line}" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>')
    return svg(g, "\n".join(b))


def app_docviewer():
    g = G()
    lens = g.rad((0, "#FFFFFF", 0.85), (1, "#B9DBFF", 0.9), cx=0.4, cy=0.35, r=0.7)
    ring = g.lin((0, "#56A8FF"), (1, "#1F63E0"))

    def art(_):
        return (f'<circle cx="74" cy="76" r="19" fill="{lens}" stroke="{ring}" stroke-width="7"/>'
                f'<path d="M88 90 L100 102" stroke="{ring}" stroke-width="9" stroke-linecap="round"/>')
    return page(lines=True, art=art)


def app_texteditor():
    g0 = None

    def art(g):
        wood = g.lin((0, "#FFC24A"), (1, "#F08C00"), x1=0, y1=0, x2=1, y2=0)
        return ('<g transform="rotate(40 76 76)">'
                f'<rect x="69" y="34" width="14" height="58" rx="2" fill="{wood}"/>'
                '<rect x="69" y="30" width="14" height="9" rx="3" fill="#FF7A9C"/>'
                '<rect x="69" y="38" width="14" height="4" fill="#C5CBD3"/>'
                '<path d="M69 92 H83 L76 106 Z" fill="#F3D9B1"/>'
                '<path d="M73.5 101 H78.5 L76 106 Z" fill="#3A3F47"/></g>')
    del g0
    return page(lines=True, art=art)


def app_code():
    g = G()
    rim = g.lin((0, "#4C5566"), (1, "#1C212B"))
    scr = g.lin((0, "#1E2535"), (1, "#121722"))
    c1 = g.lin((0, "#62C7FF"), (1, "#3E7BFF"), x1=0, y1=0, x2=1, y2=1)
    c2 = g.lin((0, "#B48CFF"), (1, "#7B5CFF"), x1=0, y1=0, x2=1, y2=1)
    b = [shadow(g, cy=118)]
    b.append(rrect(12, 12, 104, 104, 26, rim))
    b.append(rrect(17, 17, 94, 94, 21, scr))
    b.append(f'<path d="M48 44 L30 64 L48 84" fill="none" stroke="{c1}" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/>')
    b.append(f'<path d="M80 44 L98 64 L80 84" fill="none" stroke="{c1}" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/>')
    b.append(f'<path d="M70 38 L58 90" stroke="{c2}" stroke-width="8" stroke-linecap="round"/>')
    return svg(g, "\n".join(b))


def app_screenshot():
    g = G()
    disc = g.lin((0, "#62BBFF"), (1, "#1F63E8"))
    b = [shadow(g, cy=116, rx=40, op=0.2)]
    for x, y, dx, dy in ((14, 14, 1, 1), (114, 14, -1, 1), (14, 110, 1, -1), (114, 110, -1, -1)):
        b.append(f'<path d="M{x} {y + dy * 26} V{y + dy * 8} Q{x} {y} {x + dx * 8} {y} H{x + dx * 26}" fill="none" stroke="#2A3140" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/>')
    b.append(f'<circle cx="64" cy="62" r="27" fill="{disc}"/>')
    b.append('<circle cx="64" cy="62" r="15" fill="none" stroke="#FFFFFF" stroke-width="5"/>')
    return svg(g, "\n".join(b))


def app_video():
    g = G()
    tile = g.lin((0, "#3A3F4D"), (1, "#15181F"))
    tri = g.lin((0, "#72B6FF"), (1, "#7A5CFF"), x1=0, y1=0, x2=1, y2=1)
    b = [shadow(g, cy=118)]
    b.append(rrect(12, 18, 104, 92, 24, tile))
    for x in (22, 38, 54, 70, 86, 102):
        b.append(f'<rect x="{x - 4}" y="23" width="8" height="5" rx="2" fill="#FFFFFF" fill-opacity="0.25"/>')
        b.append(f'<rect x="{x - 4}" y="100" width="8" height="5" rx="2" fill="#FFFFFF" fill-opacity="0.25"/>')
    b.append(f'<path d="M52 44 Q52 38 58 41 L86 59 Q91 62 86 65 L58 83 Q52 86 52 80 Z" fill="{tri}"/>')
    return svg(g, "\n".join(b))


def app_camera():
    g = G()
    body = g.lin((0, "#5A6170"), (1, "#22262E"))
    lens = g.rad((0, "#7FC4FF"), (0.6, "#1D4FB8"), (1, "#0C1A3A"), fx=0.4, fy=0.35)
    b = [shadow(g, cy=114, rx=48)]
    b.append('<path d="M44 30 L50 20 H78 L84 30 Z" fill="#3A404B"/>')
    b.append(rrect(10, 28, 108, 78, 18, body))
    b.append('<rect x="11" y="29" width="106" height="76" rx="17" fill="none" stroke="#FFFFFF" stroke-opacity="0.18" stroke-width="1.5"/>')
    b.append('<circle cx="64" cy="67" r="29" fill="#E9EDF2"/>')
    b.append(f'<circle cx="64" cy="67" r="22" fill="{lens}"/>')
    b.append('<circle cx="56" cy="59" r="5" fill="#FFFFFF" fill-opacity="0.75"/>')
    b.append('<circle cx="98" cy="42" r="4" fill="#FFB020"/>')
    return svg(g, "\n".join(b))


def app_contacts():
    g = G()
    card = g.lin((0, "#FFFFFF"), (1, "#E7ECF2"))
    av = g.lin((0, "#7CC4FF"), (1, "#2F74F0"))
    b = [shadow(g, cy=118, rx=42)]
    b.append(rrect(20, 10, 88, 106, 16, card, ' stroke="#000000" stroke-opacity="0.08"'))
    for y in (30, 52, 74, 96):
        b.append(f'<rect x="14" y="{y - 3}" width="12" height="6" rx="3" fill="#8D96A3"/>')
    b.append(f'<circle cx="64" cy="48" r="16" fill="{av}"/>')
    b.append(f'<path d="M36 96 C38 78 50 72 64 72 C78 72 90 78 92 96 Z" fill="{av}"/>')
    return svg(g, "\n".join(b))


def app_help():
    g = G()
    ring = g.lin((0, "#FFFFFF"), (1, "#DDE3EA"))
    red = g.lin((0, "#FF6B6F"), (1, "#E3343A"))
    b = [shadow(g, cy=118, rx=42)]
    b.append(f'<circle cx="64" cy="62" r="40" fill="none" stroke="{ring}" stroke-width="26"/>')
    for i in range(4):
        a0 = math.radians(i * 90 + 20)
        a1 = math.radians(i * 90 + 70)
        r = 40
        x0, y0 = 64 + r * math.cos(a0), 62 + r * math.sin(a0)
        x1, y1 = 64 + r * math.cos(a1), 62 + r * math.sin(a1)
        b.append(f'<path d="M{x0:.2f} {y0:.2f} A{r} {r} 0 0 1 {x1:.2f} {y1:.2f}" fill="none" stroke="{red}" stroke-width="26"/>')
    b.append('<circle cx="64" cy="62" r="53" fill="none" stroke="#000000" stroke-opacity="0.08" stroke-width="1.5"/>')
    b.append('<circle cx="64" cy="62" r="27" fill="none" stroke="#000000" stroke-opacity="0.10" stroke-width="1.5"/>')
    return svg(g, "\n".join(b))


def app_info():
    g = G()
    disc = g.lin((0, "#62BBFF"), (1, "#1F63E8"))
    b = [shadow(g, cy=118, rx=42)]
    b.append(f'<circle cx="64" cy="62" r="52" fill="{disc}"/>')
    b.append('<circle cx="64" cy="62" r="50.5" fill="none" stroke="#FFFFFF" stroke-opacity="0.3" stroke-width="1.5"/>')
    b.append('<circle cx="64" cy="38" r="7" fill="#FFFFFF"/>')
    b.append('<path d="M64 56 V88" stroke="#FFFFFF" stroke-width="12" stroke-linecap="round"/>')
    return svg(g, "\n".join(b))


def app_nightlight():
    g = G()
    tile = g.lin((0, "#4A4FB0"), (1, "#1F2260"))
    moon = g.lin((0, "#FFE58A"), (1, "#FFB830"))
    b = [shadow(g, cy=118)]
    b.append(rrect(12, 12, 104, 104, 26, tile))
    b.append(f'<path d="M72 30 A34 34 0 1 0 98 78 A28 28 0 1 1 72 30 Z" fill="{moon}"/>')
    b.append('<circle cx="88" cy="38" r="3" fill="#FFFFFF" fill-opacity="0.8"/><circle cx="98" cy="54" r="2" fill="#FFFFFF" fill-opacity="0.6"/>')
    return svg(g, "\n".join(b))


def app_phone():
    g = G()
    body = g.lin((0, "#4C5360"), (1, "#1E2228"))
    scr = g.lin((0, "#7CC8FF"), (1, "#3359E8"), x1=0, y1=0, x2=1, y2=1)
    b = [shadow(g, cy=120, rx=34)]
    b.append(rrect(34, 6, 60, 112, 14, body))
    b.append(rrect(38, 10, 52, 104, 11, scr))
    b.append(rrect(56, 14, 16, 5, 2.5, "#1E2228"))
    b.append('<path d="M48 70 C56 58 72 58 80 70" fill="none" stroke="#FFFFFF" stroke-width="4" stroke-linecap="round"/>')
    b.append('<path d="M54 78 C60 72 68 72 74 78" fill="none" stroke="#FFFFFF" stroke-width="4" stroke-linecap="round"/>')
    b.append('<circle cx="64" cy="86" r="3.5" fill="#FFFFFF"/>')
    return svg(g, "\n".join(b))


def app_start():
    """Lunaria mark (crescent + four-point star) on a glowing blue orb."""
    g = G()
    orb = g.rad((0, "#7ED0FF"), (0.55, "#2F8CFF"), (1, "#1550D8"), cx=0.38, cy=0.3, r=0.8)
    b = [shadow(g, cy=118, rx=40)]
    b.append(f'<circle cx="64" cy="62" r="52" fill="{orb}"/>')
    b.append('<circle cx="64" cy="62" r="50.5" fill="none" stroke="#FFFFFF" stroke-opacity="0.35" stroke-width="1.5"/>')
    b.append(crescent_path(58, 62, 30, 75, 52, 23, "#FFFFFF"))
    b.append(star_path(76, 55, 13, "#FFFFFF"))
    return svg(g, "\n".join(b))


def crescent_path(cx, cy, r, cx2, cy2, r2, fill):
    """Disc (cx, cy, r) minus disc (cx2, cy2, r2), as one path."""
    d = math.hypot(cx2 - cx, cy2 - cy)
    a = (r * r - r2 * r2 + d * d) / (2 * d)
    h = math.sqrt(max(r * r - a * a, 0))
    ux, uy = (cx2 - cx) / d, (cy2 - cy) / d
    px, py = cx + a * ux, cy + a * uy
    p1 = (px - h * uy, py + h * ux)
    p2 = (px + h * uy, py - h * ux)
    return (f'<path d="M{p1[0]:.2f} {p1[1]:.2f} A{r} {r} 0 1 1 {p2[0]:.2f} {p2[1]:.2f} '
            f'A{r2} {r2} 0 0 0 {p1[0]:.2f} {p1[1]:.2f} Z" fill="{fill}"/>')


def star_path(cx, cy, r, fill):
    k = r * 0.13
    return (f'<path d="M{cx} {cy - r} C{cx + k} {cy - k} {cx + k} {cy - k} {cx + r} {cy} '
            f'C{cx + k} {cy + k} {cx + k} {cy + k} {cx} {cy + r} C{cx - k} {cy + k} {cx - k} {cy + k} {cx - r} {cy} '
            f'C{cx - k} {cy - k} {cx - k} {cy - k} {cx} {cy - r} Z" fill="{fill}"/>')


# ------------------------------------------------------------ places / devices
def trash(full=False):
    g = G()
    glass = g.lin((0, "#FFFFFF", 0.95), (1, "#D3DCE7", 0.95))
    lid = g.lin((0, "#FFFFFF"), (1, "#C9D2DD"))
    b = [shadow(g, cy=119, rx=38)]
    if full:
        b.append('<circle cx="50" cy="30" r="12" fill="#F4F1EA" stroke="#C7CDD6" stroke-width="1.5"/>')
        b.append('<circle cx="72" cy="27" r="10" fill="#E8F1FF" stroke="#C7CDD6" stroke-width="1.5"/>')
        b.append('<path d="M60 16 L82 22 L78 38 L56 32 Z" fill="#FFFFFF" stroke="#C7CDD6" stroke-width="1.5"/>')
    b.append(f'<path d="M26 38 H102 L94 110 Q93 117 86 117 H42 Q35 117 34 110 Z" fill="{glass}" stroke="#8E99A8" stroke-opacity="0.45" stroke-width="1.5"/>')
    for x0, x1 in ((46, 50), (64, 64), (82, 78)):
        b.append(f'<path d="M{x0} 48 L{x1} 106" stroke="#9AA6B5" stroke-opacity="0.45" stroke-width="4" stroke-linecap="round"/>')
    b.append(rrect(20, 32, 88, 12, 6, lid, ' stroke="#8E99A8" stroke-opacity="0.45" stroke-width="1.5"'))
    return svg(g, "\n".join(b))


def drive(kind="hdd"):
    g = G()
    if kind == "usb":
        body = g.lin((0, "#6CC0FF"), (1, "#1E66EE"))
        b = [shadow(g, cy=116, rx=44)]
        b.append('<g transform="rotate(-35 64 64)">')
        b.append(rrect(50, 6, 28, 26, 3, "#D9DEE5", ' stroke="#8F99A6" stroke-width="1.5"'))
        b.append('<rect x="56" y="12" width="6" height="6" fill="#8F99A6"/><rect x="66" y="12" width="6" height="6" fill="#8F99A6"/>')
        b.append(rrect(42, 30, 44, 88, 14, body))
        b.append('<circle cx="64" cy="100" r="6" fill="#FFFFFF" fill-opacity="0.6"/></g>')
        return svg(g, "\n".join(b))
    body = g.lin((0, "#F6F8FA"), (1, "#B4BCC7"))
    b = [shadow(g, cy=106, rx=50)]
    b.append(rrect(12, 40, 104, 56, 14, body, ' stroke="#7F8998" stroke-opacity="0.5" stroke-width="1.5"'))
    b.append('<path d="M14 72 H114" stroke="#7F8998" stroke-opacity="0.35" stroke-width="1.5"/>')
    b.append('<circle cx="98" cy="84" r="4.5" fill="#30D158"/>')
    for x in (26, 34, 42, 50):
        b.append(f'<path d="M{x} 80 V88" stroke="#7F8998" stroke-width="3" stroke-linecap="round"/>')
    return svg(g, "\n".join(b))


def computer():
    g = G()
    frame = g.lin((0, "#3D4350"), (1, "#1C2027"))
    wall = g.lin((0, "#BFE3FF"), (0.6, "#4FA2FF"), (1, "#1E5FE0"), x1=0, y1=0, x2=1, y2=1)
    stand = g.lin((0, "#E8ECF1"), (1, "#A9B2BD"))
    b = [shadow(g, cy=118, rx=34)]
    b.append(f'<path d="M54 96 H74 L78 114 H50 Z" fill="{stand}"/>')
    b.append(rrect(40, 110, 48, 6, 3, stand))
    b.append(rrect(8, 18, 112, 80, 12, frame))
    b.append(rrect(13, 23, 102, 70, 8, wall))
    b.append('<circle cx="86" cy="44" r="18" fill="#1F6FFF" fill-opacity="0.75"/>')
    b.append(rrect(36, 82, 56, 6, 3, "#0E1923", ' fill-opacity="0.8"'))
    return svg(g, "\n".join(b))



# ------------------------------------------------------------ status icons
# Small monochrome icons (bar, volume / brightness popups). They follow the
# color scheme like Breeze's: KDE recolours everything drawn with the
# ColorScheme-Text class.
def mono(body):
    return ('<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24">\n'
            '<style id="current-color-scheme" type="text/css">.ColorScheme-Text { color:#232629; }</style>\n'
            f'<g class="ColorScheme-Text" fill="none" stroke="currentColor" stroke-width="1.8" '
            f'stroke-linecap="round" stroke-linejoin="round">{body}</g>\n</svg>\n')


SPEAKER = ('<path d="M3.8 9.3 H6.6 L10.6 5.6 Q11.4 5 11.4 6 V18 Q11.4 19 10.6 18.4 L6.6 14.7 H3.8 '
           'Q3 14.7 3 13.9 V10.1 Q3 9.3 3.8 9.3 Z" fill="currentColor"/>')
WAVES = ('<path d="M14.6 9.6 Q15.9 12 14.6 14.4"/>',
         '<path d="M16.9 7.6 Q19.4 12 16.9 16.4"/>',
         '<path d="M19.2 5.6 Q22.9 12 19.2 18.4"/>')


def volume(level):
    """level: 0 (zero), 1 low, 2 medium, 3 high, -1 muted."""
    b = SPEAKER
    if level < 0:
        b += '<path d="M15.5 9.5 L20.5 14.5"/><path d="M20.5 9.5 L15.5 14.5"/>'
    else:
        for i, w in enumerate(WAVES):
            if i < level:
                b += w
            else:
                b += w.replace('/>', ' stroke-opacity="0.3"/>')
    return mono(b)


def microphone(level):
    """level: 1 low, 2 medium, 3 high, -1 muted."""
    b = '<rect x="8.6" y="2.8" width="6.8" height="11.4" rx="3.4"/>'
    if level > 0:
        h = {1: 3.2, 2: 5.6, 3: 8.4}[level]
        b += f'<rect x="10.3" y="{12.5 - h:.1f}" width="3.4" height="{h:.1f}" rx="1.7" fill="currentColor" stroke="none"/>'
    b += '<path d="M5.8 11 Q5.8 17.2 12 17.2 Q18.2 17.2 18.2 11"/><path d="M12 17.2 V20.8"/><path d="M9 20.8 H15"/>'
    if level < 0:
        b += '<path d="M4.5 3.5 L19.5 20.5"/>'
    return mono(b)


def brightness(level):
    """level: 0 off, 1 low, 2 medium, 3 high."""
    core = '<circle cx="12" cy="12" r="3.8"' + (' fill="currentColor"/>' if level >= 2 else '/>')
    b = core
    if level > 0:
        r1, r2 = 6.6, {1: 7.4, 2: 8.6, 3: 9.9}[level]
        for i in range(8):
            a = i * math.pi / 4
            x1, y1 = 12 + r1 * math.cos(a), 12 + r1 * math.sin(a)
            x2, y2 = 12 + r2 * math.cos(a), 12 + r2 * math.sin(a)
            b += f'<path d="M{x1:.2f} {y1:.2f} L{x2:.2f} {y2:.2f}"/>'
    return mono(b)


def add_status(name, text, *aliases):
    names = [name + "-symbolic"]
    for a in aliases:
        names += [a, a + "-symbolic"]
    add("status", name, text, *names)

# ------------------------------------------------------------ catalogue
def build():
    # applications
    add("apps", "system-file-manager", folder(), "org.kde.dolphin", "dolphin",
        "org.gnome.Nautilus", "nautilus", "thunar", "org.xfce.thunar", "nemo", "pcmanfm", "pcmanfm-qt", "caja")
    add("apps", "utilities-terminal", app_terminal(), "org.kde.konsole", "konsole", "org.gnome.Terminal",
        "gnome-terminal", "org.gnome.Console", "kgx", "xterm", "org.xfce.terminal", "xfce4-terminal", "qterminal",
        "org.kde.yakuake", "yakuake", "lxterminal", "terminator", "tilix", "com.gexperts.Tilix")
    add("apps", "preferences-system", app_settings(), "systemsettings", "org.kde.systemsettings",
        "gnome-control-center", "org.gnome.Settings", "gnome-settings", "xfce4-settings-manager",
        "org.xfce.settings.manager", "applications-system")
    add("apps", "accessories-calculator", app_calculator(), "org.kde.kcalc", "kcalc", "org.gnome.Calculator",
        "gnome-calculator", "galculator", "qalculate", "qalculate-qt", "io.github.Qalculate",
        "org.kde.kalk", "kalk", "speedcrunch")
    add("apps", "preferences-system-time", app_clock(), "org.kde.kclock", "kclock", "org.gnome.clocks",
        "gnome-clocks", "time-admin", "preferences-desktop-time")
    add("apps", "multimedia-audio-player", app_music(), "org.kde.elisa", "elisa", "rhythmbox",
        "org.gnome.Rhythmbox3", "org.gnome.Music", "gnome-music", "juk", "org.kde.juk", "strawberry",
        "org.strawberrymusicplayer.strawberry", "amarok", "org.kde.amarok", "clementine", "lollypop",
        "org.gnome.Lollypop", "audacious", "applications-multimedia")
    add("apps", "multimedia-photo-viewer", app_photos(), "org.kde.gwenview", "gwenview", "eog",
        "org.gnome.eog", "org.gnome.Loupe", "shotwell", "org.gnome.Shotwell", "gthumb", "org.kde.koko", "koko",
        "ristretto", "org.xfce.ristretto", "org.gnome.Photos", "gnome-photos", "applications-graphics")
    add("apps", "accessories-notes", app_notes(), "org.kde.knotes", "knotes", "gnote", "org.gnome.Gnote",
        "xpad", "org.kde.marknote", "marknote", "com.github.reds.notes")
    add("apps", "accessories-text-editor", app_texteditor(), "org.kde.kwrite", "kwrite", "gedit", "org.gnome.gedit",
        "org.gnome.TextEditor", "gnome-text-editor", "mousepad", "org.xfce.mousepad", "pluma",
        "featherpad", "leafpad", "xed")
    add("apps", "accessories-code-editor", app_code(), "org.kde.kate", "kate",
        "org.kde.kdevelop", "kdevelop", "applications-development", "org.gnome.Builder", "geany")
    add("apps", "weather-widget", app_weather(), "org.kde.kweather", "kweather", "org.gnome.Weather",
        "gnome-weather")
    add("apps", "internet-web-browser", app_browser(), "org.kde.falkon", "falkon",
        "org.gnome.Epiphany", "epiphany", "org.kde.konqueror", "konqueror", "applications-internet")
    add("apps", "internet-mail", app_mail(), "org.kde.kmail2", "kmail", "kmail2", "evolution",
        "org.gnome.Evolution", "geary", "org.gnome.Geary", "applications-mail", "mailnag")
    add("apps", "office-calendar", app_calendar(), "org.kde.merkuro.calendar", "org.kde.kalendar", "kalendar",
        "korganizer", "org.kde.korganizer", "org.gnome.Calendar", "gnome-calendar", "x-office-calendar")
    add("apps", "system-software-install", app_store(), "plasmadiscover", "org.kde.discover", "org.gnome.Software",
        "gnome-software", "system-software-update", "update-manager",
        "softwarecenter", "applications-other", "org.kde.discover.notifier",
        "com.github.tchx84.Flatseal", "wine", "wine-installer", "lunaria-package-installer")
    add("apps", "utilities-archiver", app_archive(), "org.kde.ark", "ark", "file-roller", "org.gnome.FileRoller",
        "engrampa", "xarchiver", "org.gnome.ArchiveManager")
    add("apps", "utilities-system-monitor", app_monitor(), "org.kde.plasma-systemmonitor", "plasma-systemmonitor",
        "ksysguard", "gnome-system-monitor", "org.gnome.SystemMonitor", "htop", "btop",
        "io.missioncenter.MissionCenter", "org.xfce.taskmanager", "xfce4-taskmanager")
    add("apps", "accessories-document-viewer", app_docviewer(), "org.kde.okular", "okular", "evince",
        "org.gnome.Evince", "org.gnome.Papers", "atril", "zathura", "org.pwmt.zathura",
        "accessories-dictionary")
    add("apps", "applets-screenshooter", app_screenshot(), "org.kde.spectacle", "spectacle", "gnome-screenshot",
        "org.gnome.Screenshot", "accessories-screenshot", "flameshot", "org.flameshot.Flameshot",
        "screengrab", "ksnip", "xfce4-screenshooter", "org.xfce.screenshooter")
    add("apps", "multimedia-video-player", app_video(), "org.kde.haruna", "haruna", "org.kde.dragonplayer",
        "dragonplayer", "totem", "org.gnome.Totem", "mpv", "io.mpv.Mpv", "smplayer", "celluloid",
        "io.github.celluloid_player.Celluloid", "org.gnome.Showtime", "parole",
        "org.xfce.Parole", "applications-video")
    add("apps", "accessories-camera", app_camera(), "org.kde.kamoso", "kamoso", "cheese", "org.gnome.Cheese",
        "org.gnome.Snapshot", "webcamoid")
    add("apps", "x-office-address-book", app_contacts(), "org.kde.kaddressbook", "kaddressbook", "org.gnome.Contacts",
        "gnome-contacts", "office-address-book")
    add("apps", "help-browser", app_help(), "org.kde.khelpcenter", "khelpcenter", "help-contents", "yelp",
        "org.gnome.Yelp")
    add("apps", "hwinfo", app_info(), "org.kde.kinfocenter", "kinfocenter",
        "preferences-system-details", "hardinfo")
    add("apps", "night-light", app_nightlight(), "redshift", "redshift-gtk", "gammastep",
        "preferences-desktop-display-nightcolor")
    add("apps", "kdeconnect", app_phone(), "org.kde.kdeconnect.app", "org.kde.kdeconnect", "kdeconnect-app",
        "org.kde.kdeconnect.sms", "gsconnect", "org.gnome.Shell.Extensions.GSConnect")
    # never name an icon "lunaria": KDE strips "lunaria-start" (the launcher logo,
    # in hicolor) down to "lunaria" and would find it here first
    add("apps", "start-here", app_start(), "start-here-kde", "distributor-logo")
    add("apps", "partitionmanager", drive(), "org.kde.partitionmanager", "gnome-disks", "org.gnome.DiskUtility",
        "gparted", "baobab", "org.gnome.baobab", "filelight", "org.kde.filelight")

    # places
    for name, gl, aliases in (
        ("folder", None, ("inode-directory", "folder-blue", "folder-default", "folder-closed")),
        ("user-home", "home", ("folder-home", "folder-blue-home")),
        ("user-desktop", "desktop", ("folder-desktop",)),
        ("folder-documents", "documents", ("folder-txt", "folder-text", "folder-blue-documents")),
        ("folder-download", "download", ("folder-downloads", "folder-blue-download")),
        ("folder-music", "music", ("folder-sound", "folder-audio", "folder-blue-music")),
        ("folder-pictures", "pictures", ("folder-images", "folder-image", "folder-photos", "folder-blue-pictures")),
        ("folder-videos", "videos", ("folder-video", "folder-movies", "folder-blue-videos")),
        ("folder-templates", "templates", ("folder-blue-templates",)),
        ("folder-publicshare", "public", ("folder-public", "folder-blue-public")),
        ("folder-remote", "network", ("folder-network", "network-workgroup", "folder-html", "folder-www")),
        ("folder-development", "code", ("folder-code", "folder-script", "folder-projects")),
        ("folder-recent", "recent", ("document-open-recent-folder",)),
        ("folder-cloud", "cloud", ("folder-onedrive", "folder-dropbox", "folder-nextcloud", "folder-gdrive")),
        ("folder-games", "games", ("folder-steam",)),
        ("folder-git", "git", ("folder-github", "folder-gitlab")),
        ("folder-favorites", "star", ("folder-bookmark", "folder-important")),
    ):
        add("places", name, folder(gl), *aliases)
    add("places", "folder-open", folder(open_=True), "folder-drag-accept", "folder-visiting", "inode-directory-open")
    add("places", "user-trash", trash(), "trashcan_empty", "user-trash-empty", "emptytrash")
    add("places", "user-trash-full", trash(full=True), "trashcan_full")

    # devices
    add("devices", "drive-harddisk", drive(), "drive-harddisk-solidstate", "drive-harddisk-system",
        "drive-harddisk-root", "drive-partition", "harddrive", "drive-multidisk", "drive-harddisk-usb")
    add("devices", "drive-removable-media", drive("usb"), "drive-removable-media-usb", "drive-removable-media-usb-pendrive",
        "media-flash", "media-removable")
    add("devices", "computer", computer(), "computer-laptop", "computer-desktop", "video-display",
        "preferences-desktop-display")

    # status: volume, microphone and brightness (bar and on-screen popups)
    add_status("audio-volume-high", volume(3), "audio-volume-high-danger", "player-volume", "audio-on",
               "audio-ready", "audio-speakers", "audio-volume-overamplified")
    add_status("audio-volume-medium", volume(2))
    add_status("audio-volume-low", volume(1), "audio-volume-low-danger")
    add_status("audio-volume-zero", volume(0), "audio-volume-off")
    add_status("audio-volume-muted", volume(-1), "player-volume-muted", "audio-off",
               "audio-volume-muted-blocking")
    add_status("microphone-sensitivity-high", microphone(3), "audio-input-microphone-high",
               "audio-input-microphone", "microphone")
    add_status("microphone-sensitivity-medium", microphone(2), "audio-input-microphone-medium")
    add_status("microphone-sensitivity-low", microphone(1), "audio-input-microphone-low")
    add_status("microphone-sensitivity-muted", microphone(-1), "audio-input-microphone-muted",
               "microphone-disabled", "mic-off")
    add_status("display-brightness-high", brightness(3), "video-display-brightness", "brightness-high",
               "high-brightness", "display-brightness")
    add_status("display-brightness-medium", brightness(2), "brightness-medium")
    add_status("display-brightness-low", brightness(1), "brightness-low", "low-brightness")
    add_status("display-brightness-off", brightness(0), "brightness-off")

    # mimetypes
    add("mimetypes", "text-x-generic", page(lines=True), "text-plain", "text-x-readme", "text-markdown",
        "text-x-log", "text-x-changelog", "text-x-copying", "text-x-authors", "text-rtf", "application-rtf",
        # plain texts the fallback packs draw as something else (WhiteSur shows
        # a "CHANGELOG" page for todo.txt, whose type is text/x-todo-txt)
        "text-x-todo-txt", "text-x-credits", "text-x-install", "text-x-nfo", "text-x-rst", "text-x-setext",
        "text-x-txt2tags", "text-org", "text-richtext", "text-tab-separated-values", "text-vnd.kde.kcrash-report",
        "text-csv")
    add("mimetypes", "unknown", page(), "application-octet-stream", "application-x-zerosize")
    add("mimetypes", "application-pdf", page("documents", "#FF5A5F", "#D92D35"), "application-x-pdf",
        "application-postscript", "image-x-eps", "application-epub+zip", "application-x-mobipocket-ebook")
    add("mimetypes", "image-x-generic", page(art=picture_art), "image-png", "image-jpeg", "image-gif", "image-webp",
        "image-bmp", "image-tiff", "image-svg+xml", "image-x-xcf", "image-avif", "image-heif", "image-x-icon",
        "image-vnd.microsoft.icon", "image-jxl", "image-x-portable-pixmap", "image-x-krita", "application-x-krita")
    add("mimetypes", "audio-x-generic", page("music", "#FF6A9E", "#E3125A"), "audio-mpeg", "audio-mp3", "audio-flac",
        "audio-x-flac", "audio-x-wav", "audio-ogg", "audio-x-vorbis+ogg", "audio-aac", "audio-mp4", "audio-x-m4a",
        "audio-webm", "audio-x-opus+ogg", "audio-x-mpegurl", "audio-x-scpls")
    add("mimetypes", "video-x-generic", page("videos", "#8F7BFF", "#5A3FE0"), "video-mp4", "video-x-matroska",
        "video-webm", "video-quicktime", "video-x-msvideo", "video-mpeg", "video-ogg", "video-x-flv", "video-3gpp")
    add("mimetypes", "package-x-generic", page("box", "#E8A867", "#B57A40"), "application-x-archive",
        "application-zip", "application-x-zip", "application-x-tar", "application-x-compressed-tar",
        "application-x-bzip-compressed-tar", "application-x-xz-compressed-tar", "application-x-zstd-compressed-tar",
        "application-x-7z-compressed", "application-x-rar", "application-vnd.rar", "application-gzip",
        "application-x-gzip", "application-x-bzip", "application-x-xz", "application-zstd", "application-x-lzma",
        "application-java-archive", "application-x-java-archive", "application-x-cpio")
    add("mimetypes", "x-office-document", page("documents", "#4F9BFF", "#1F5FE0"),
        "application-vnd.oasis.opendocument.text", "application-msword",
        "application-vnd.openxmlformats-officedocument.wordprocessingml.document", "application-x-abiword",
        "application-vnd.oasis.opendocument.text-template", "x-office-document-template")
    add("mimetypes", "x-office-spreadsheet", page("grid", "#3DD68C", "#1E9E5A"),
        "application-vnd.oasis.opendocument.spreadsheet", "application-vnd.ms-excel",
        "application-vnd.openxmlformats-officedocument.spreadsheetml.sheet", "x-office-spreadsheet-template")
    add("mimetypes", "x-office-presentation", page("slides", "#FFA347", "#F26B0F"),
        "application-vnd.oasis.opendocument.presentation", "application-vnd.ms-powerpoint",
        "application-vnd.openxmlformats-officedocument.presentationml.presentation", "x-office-presentation-template")
    add("mimetypes", "text-html", page("network", "#56B4FF", "#1F63E8"), "application-xhtml+xml", "text-xml",
        "application-xml", "application-x-mswinurl", "text-x-uri", "application-x-desktop", "text-css")
    add("mimetypes", "text-x-script", page("code", "#3C4454", "#1A1F29"), "application-x-shellscript",
        "text-x-python", "text-x-python3", "application-x-python-bytecode", "text-x-csrc", "text-x-chdr",
        "text-x-c++src", "text-x-c++hdr", "text-x-c", "text-x-java", "text-x-rust", "text-rust", "text-x-go",
        "application-javascript", "text-javascript", "application-json", "text-x-makefile", "text-x-cmake",
        "application-x-yaml", "text-x-yaml", "application-toml", "text-x-lua", "text-x-php", "application-x-php",
        "text-x-ruby", "application-x-ruby", "text-x-qml", "application-sql", "text-x-sql", "text-x-patch",
        "text-x-diff", "application-x-perl", "text-x-perl", "application-typescript", "text-x-typescript",
        "text-x-kotlin", "text-x-csharp", "text-x-swift", "text-x-haskell", "text-x-tex", "text-x-source",
        "text-x-basic", "text-x-vb", "text-vbscript", "text-x-pascal", "text-x-fortran", "text-x-objcsrc",
        "text-x-objc++src", "text-x-scala", "text-x-groovy", "text-x-gradle", "text-x-vala", "text-x-nim",
        "text-x-erlang", "text-x-elixir", "text-x-ocaml", "text-x-emacs-lisp", "text-x-common-lisp",
        "text-x-scheme", "text-x-scss", "text-x-sass", "text-x-meson", "text-x-systemd-unit",
        "text-x-dbus-service", "text-x-rpm-spec", "text-x-matlab", "text-julia", "text-tcl", "text-x-typst",
        "text-x-verilog", "text-x-vhdl", "text-x-bibtex")
    add("mimetypes", "application-x-executable", page("download", "#5FA8FF", "#1F6FEB"),
        "application-x-ms-dos-executable", "application-x-msdownload", "application-x-msi",
        "application-vnd.microsoft.portable-executable", "application-vnd.debian.binary-package",
        "application-x-deb", "application-x-rpm", "application-x-redhat-package-manager",
        "application-vnd.flatpak.ref", "application-vnd.flatpak", "application-vnd.appimage",
        "application-x-appimage", "application-x-sharedlib", "application-x-object",
        "application-x-ms-shortcut", "application-x-iso9660-image", "application-x-cd-image",
        "application-x-raw-disk-image", "application-x-sh")
    add("mimetypes", "font-x-generic", page("font", "#6F7782", "#3F4650"), "application-x-font-ttf",
        "font-ttf", "font-otf", "font-woff", "font-woff2", "application-x-font-otf", "application-x-font-type1",
        "application-x-font-pcf", "application-vnd.ms-opentype")
    add("mimetypes", "application-x-cd-image-disc", page("disc", "#9AA6B5", "#5E6977"),
        "application-x-bittorrent", "application-x-cue", "application-x-vmdk", "application-x-virtualbox-vdi")


INDEX = """[Icon Theme]
Name=Lunaria
Comment=Icons for Lunaria: glossy free-form app icons, blue folders, white pages
Inherits=WhiteSur,Papirus-Light,breeze,hicolor
Example=folder
DisplayDepth=32
FollowsColorScheme=true
DesktopDefault=48
ToolbarDefault=22
MainToolbarDefault=22
SmallDefault=16
PanelDefault=48
DialogDefault=32

Directories={dirs}
"""


def write_theme():
    shutil.rmtree(OUT, ignore_errors=True)
    dirs = []
    for ctx, label in CONTEXTS.items():
        d = f"{ctx}/scalable"
        dirs.append(d)
        os.makedirs(os.path.join(OUT, d), exist_ok=True)
    text = INDEX.format(dirs=",".join(dirs))
    for ctx, label in CONTEXTS.items():
        text += f"\n[{ctx}/scalable]\nSize=64\nMinSize=16\nMaxSize=512\nContext={label}\nType=Scalable\n"
    with open(os.path.join(OUT, "index.theme"), "w") as f:
        f.write(text)
    count = links = 0
    seen = set()
    for (ctx, name), text in sorted(ICONS.items()):
        path = os.path.join(OUT, ctx, "scalable", name + ".svg")
        assert name not in seen, name
        seen.add(name)
        with open(path, "w") as f:
            f.write(text)
        count += 1
        for alias in ALIASES[(ctx, name)]:
            assert alias not in seen, alias
            seen.add(alias)
            os.symlink(name + ".svg", os.path.join(OUT, ctx, "scalable", alias + ".svg"))
            links += 1
    print(f"Lunaria icons: {count} drawings, {links} aliases -> {os.path.relpath(OUT, ROOT)}")


if __name__ == "__main__":
    build()
    write_theme()

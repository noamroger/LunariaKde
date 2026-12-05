#!/usr/bin/env python3
"""Generates the Lunaria theme files (color schemes, Plasma style, Aurorae
window decorations, launcher icon, wallpaper sources) from a single palette.

Style matched to the LunariaOS preview videos:
- light, almost white apps, very rounded corners, large soft shadows;
- vivid blue accent;
- floating bottom taskbar and popups (launcher, notifications) in dark
  slate glass;
- monochrome window buttons: dash, filled rounded square, cross.

Usage: python3 tools/generate.py   then run ./install.sh again
"""
import json
import os
import random

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

PAD = int(os.environ.get("LUNARIA_PAD", "28"))

PALETTES = {
    # LunariaOS light mode (references of 2026-12-05): #F5F8FB windows,
    # white cards, #4781FF accent
    "light": {
        "id": "LunariaLight", "name": "Lunaria",
        "window": "#F5F8FB", "view": "#FFFFFF", "alt": "#EEF2F7",
        "button": "#FFFFFF", "header": "#F5F8FB", "tooltip": "#FFFFFF",
        "complementary": "#0B1622",
        "fg": "#15191F", "fg_inactive": "#6B7480",
        "accent": "#4781FF", "hover": "#6C9BFF",
        "link": "#3F78F2", "visited": "#7B5CF5",
        "negative": "#E5484D", "neutral": "#F5A524", "positive": "#30A46C",
        "sel_bg": "#4781FF", "sel_fg": "#FFFFFF",
        "title_bg": "#F5F8FB", "title_border": "#FFFFFF", "title_border_op": 0.95,
        "rim": 2, "outline": "#000000", "outline_op": 0.07,
        "shadow": 0.16, "shadow_inactive": 0.09,
        "glyph": "#111318", "glyph_inactive": "#9AA1AB",
        "pill": "#FFFFFF", "pill_border": "#000000", "pill_border_op": 0.05,
        "btn_hover": "#E8EDF4",
    },
    # LunariaOS dark mode: near-black neutral windows, #17191D cards
    "dark": {
        "id": "LunariaDark", "name": "Lunaria Dark",
        "window": "#0C0E11", "view": "#17191D", "alt": "#121418",
        "button": "#1D2025", "header": "#0C0E11", "tooltip": "#1D2025",
        "complementary": "#0B1622",
        "fg": "#F2F4F7", "fg_inactive": "#8A9099",
        "accent": "#2F8CFF", "hover": "#5AA3FF",
        "link": "#5AA3FF", "visited": "#A68CFA",
        "negative": "#F2555A", "neutral": "#F5B340", "positive": "#3DD68C",
        "sel_bg": "#2F8CFF", "sel_fg": "#FFFFFF",
        "title_bg": "#0C0E11", "title_border": "#C9D3E0", "title_border_op": 0.30,
        "rim": 2, "outline": "#000000", "outline_op": 0.5,
        "shadow": 0.45, "shadow_inactive": 0.25,
        "glyph": "#F2F4F7", "glyph_inactive": "#6B7480",
        "pill": "#1D2025", "pill_border": "#FFFFFF", "pill_border_op": 0.04,
        "btn_hover": "#2C3037",
    },
}

# "Shell": taskbar, launcher, notifications (always dark). Measured on the
# references: the bar reads #2D3944 over a #CBE4FD wallpaper and #000F1B over
# a dark one, i.e. an almost black navy glass at ~80 %.
SHELL = {
    "id": "LunariaShell", "name": "Lunaria Shell",
    "window": "#0E1923", "view": "#14202B", "alt": "#1A2733",
    "button": "#26323E", "header": "#0E1923", "tooltip": "#0E1923",
    "complementary": "#0E1923",
    "fg": "#F2F5F8", "fg_inactive": "#A7B0BC",
    "accent": "#4781FF", "hover": "#6C9BFF",
    "link": "#6FA3FA", "visited": "#A68CFA",
    "negative": "#F2555A", "neutral": "#F5B340", "positive": "#3DD68C",
    "sel_bg": "#4781FF", "sel_fg": "#FFFFFF",
    "title_bg": "#0E1923",
}
PANEL_OPACITY = 0.80     # taskbar glass
DIALOG_OPACITY = 0.62    # popups, launcher, notifications: lighter glass


def rgb(h):
    h = h.lstrip("#")
    return ",".join(str(int(h[i:i + 2], 16)) for i in (0, 2, 4))


def write(rel, text):
    path = os.path.join(ROOT, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)


# ---------------------------------------------------------------- couleurs KDE
def scheme_text(p):
    def group(bg, alt, fg=None, active=None):
        fg = fg or p["fg"]
        active = active or p["accent"]
        return (
            f"BackgroundAlternate={rgb(alt)}\nBackgroundNormal={rgb(bg)}\n"
            f"DecorationFocus={rgb(p['accent'])}\nDecorationHover={rgb(p['hover'])}\n"
            f"ForegroundActive={rgb(active)}\nForegroundInactive={rgb(p['fg_inactive'])}\n"
            f"ForegroundLink={rgb(p['link'])}\nForegroundNegative={rgb(p['negative'])}\n"
            f"ForegroundNeutral={rgb(p['neutral'])}\nForegroundNormal={rgb(fg)}\n"
            f"ForegroundPositive={rgb(p['positive'])}\nForegroundVisited={rgb(p['visited'])}\n")

    return "\n".join([
        "[ColorEffects:Disabled]\nColor=56,56,56\nColorAmount=0\nColorEffect=0\n"
        "ContrastAmount=0.65\nContrastEffect=1\nIntensityAmount=0.1\nIntensityEffect=2\n",
        "[ColorEffects:Inactive]\nChangeSelectionColor=true\nColor=112,111,110\n"
        "ColorAmount=0.025\nColorEffect=2\nContrastAmount=0.1\nContrastEffect=2\n"
        "Enable=false\nIntensityAmount=0\nIntensityEffect=0\n",
        "[Colors:Button]\n" + group(p["button"], p["alt"]),
        "[Colors:Complementary]\n" + group(SHELL["window"], SHELL["alt"], SHELL["fg"]),
        "[Colors:Header]\n" + group(p["header"], p["header"]),
        "[Colors:Header][Inactive]\n" + group(p["header"], p["header"]),
        "[Colors:Selection]\n" + group(p["sel_bg"], p["sel_bg"], p["sel_fg"], p["sel_fg"]),
        "[Colors:Tooltip]\n" + group(p["tooltip"], p["tooltip"]),
        "[Colors:View]\n" + group(p["view"], p["alt"]),
        "[Colors:Window]\n" + group(p["window"], p["alt"]),
        f"[General]\nColorScheme={p['id']}\nName={p['name']}\nshadeSortColumn=true\n",
        "[KDE]\ncontrast=4\n",
        f"[WM]\nactiveBackground={rgb(p['title_bg'])}\nactiveBlend={rgb(p['fg'])}\n"
        f"activeForeground={rgb(p['fg'])}\ninactiveBackground={rgb(p['title_bg'])}\n"
        f"inactiveBlend={rgb(p['fg_inactive'])}\ninactiveForeground={rgb(p['fg_inactive'])}\n",
    ])


def color_schemes():
    for p in PALETTES.values():
        write(f"color-schemes/{p['id']}.colors", scheme_text(p))


# ------------------------------------------------- cadres SVG (Plasma / Aurorae)
def frame_svg(frames, center=40):
    """Builds an SVG holding one or more 9-slice frames (topleft, top,
    topright, left, center, right, bottomleft, bottom, bottomright).
    Each frame is a dict:
      prefix, fill, op, r (radius), pad (shadow margin), shadow (max opacity),
      border, border_op.
    The shadow is drawn as concentric filled rings because QtSvg does not
    support blur filters. Only fills are used: a stroke grows the element's
    bounding box by half a pixel, which creates visible seams between slices."""
    parts = []
    y0 = 0
    maxw = 0
    for fr in frames:
        prefix, f_fill, f_op = fr["prefix"], fr["fill"], fr["op"]
        r, pad = fr["r"], fr.get("pad", 0)
        shadow_op = fr.get("shadow", 0.0)
        border, border_op = fr.get("border", "#FFFFFF"), fr.get("border_op", 0)
        bw = fr.get("border_w", 1)
        S = pad + r
        W = 2 * S + center
        maxw = max(maxw, W)
        layers = list(range(pad))
        fill_attr = (f'class="ColorScheme-Background" fill="currentColor"'
                     if f_fill == "theme" else f'fill="{f_fill}"')

        def a(d):
            t = (d + 1) / pad
            return round(shadow_op * t * t, 4)

        def pid(name):
            return f"{prefix}-{name}" if prefix else name

        def mapper(kind):
            # canonical coordinates: outer corner at (0,0), arc center at (S,S)
            mx = kind in ("topright", "bottomright")
            my = kind in ("bottomleft", "bottomright")
            return (lambda x, y: (round(S - x if mx else x, 3), round(S - y if my else y, 3))), (1 if mx == my else 0)

        def ring(m, sweep, r_out, r_in):
            """Filled quarter ring (no stroke, see frame_svg)."""
            o = 0 if sweep else 1   # outer arc direction
            i = 1 - o               # inner arc goes back the other way
            p1 = m(S, S - r_out); p2 = m(S - r_out, S)
            p3 = m(S - r_in, S); p4 = m(S, S - r_in)
            d = f"M {p1[0]} {p1[1]} A {r_out} {r_out} 0 0 {o} {p2[0]} {p2[1]} L {p3[0]} {p3[1]} "
            if r_in > 0:
                d += f"A {r_in} {r_in} 0 0 {i} {p4[0]} {p4[1]} Z"
            else:
                d += "Z"
            return d

        def corner(name, tx, ty, _rot):
            m0, keep = mapper(name)
            m = lambda x, y: (lambda a, b: (round(a + tx, 3), round(b + ty, 3)))(*m0(x, y))
            sweep = keep
            g = [f'<g id="{pid(name)}">']
            for d in layers:
                g.append(f'<path d="{ring(m, sweep, S - d, S - d - 1)}" fill="#000000" fill-opacity="{a(d)}"/>')
            g.append(f'<path d="{ring(m, sweep, r, 0)}" {fill_attr} fill-opacity="{f_op}"/>')
            if border_op:
                g.append(f'<path d="{ring(m, sweep, r, r - bw)}" fill="{border}" fill-opacity="{border_op}"/>')
            if pad == 0:
                ox, oy = m(0, 0); px, py = m(S, S)
                g.append(f'<rect x="{min(ox,px)}" y="{min(oy,py)}" width="{S}" height="{S}" fill="#000000" fill-opacity="0.002"/>')
            g.append('</g>')
            return "\n".join(g)

        def hedge(name, tx, ty, flip):
            yy = (lambda y, h: ty + (S - y - h if flip else y))
            g = [f'<g id="{pid(name)}">']
            for d in layers:
                g.append(f'<rect x="{tx}" y="{yy(d, 1)}" width="{center}" height="1" fill="#000000" fill-opacity="{a(d)}"/>')
            g.append(f'<rect x="{tx}" y="{yy(pad, r)}" width="{center}" height="{r}" {fill_attr} fill-opacity="{f_op}"/>')
            if border_op:
                g.append(f'<rect x="{tx}" y="{yy(pad, bw)}" width="{center}" height="{bw}" fill="{border}" fill-opacity="{border_op}"/>')
            g.append('</g>')
            return "\n".join(g)

        def vedge(name, tx, ty, flip):
            xx = (lambda x, w: tx + (S - x - w if flip else x))
            g = [f'<g id="{pid(name)}">']
            for d in layers:
                g.append(f'<rect x="{xx(d, 1)}" y="{ty}" width="1" height="{center}" fill="#000000" fill-opacity="{a(d)}"/>')
            g.append(f'<rect x="{xx(pad, r)}" y="{ty}" width="{r}" height="{center}" {fill_attr} fill-opacity="{f_op}"/>')
            if border_op:
                g.append(f'<rect x="{xx(pad, bw)}" y="{ty}" width="{bw}" height="{center}" fill="{border}" fill-opacity="{border_op}"/>')
            g.append('</g>')
            return "\n".join(g)

        y = y0
        parts.append(corner("topleft", 0, y, 0))
        parts.append(hedge("top", S, y, False))
        parts.append(corner("topright", S + center, y, 90))
        parts.append(vedge("left", 0, y + S, False))
        parts.append(f'<rect id="{pid("center")}" x="{S}" y="{y+S}" width="{center}" '
                     f'height="{center}" {fill_attr} fill-opacity="{f_op}"/>')
        parts.append(vedge("right", S + center, y + S, True))
        parts.append(corner("bottomleft", 0, y + S + center, 270))
        parts.append(hedge("bottom", S, y + S + center, True))
        parts.append(corner("bottomright", S + center, y + S + center, 180))
        # optional content margins (Plasma "hint-*-margin" elements): the
        # element's width or height is the margin, whatever the radius
        for side, m in fr.get("margins", {}).items():
            w, h = (m, 1) if side in ("left", "right") else (1, m)
            parts.append(f'<rect id="{pid("hint-" + side + "-margin")}" x="0" y="{y + W + 2}" '
                         f'width="{w}" height="{h}" fill="#000000" fill-opacity="0.002"/>')
        y0 += W + 20

    css = ('<style type="text/css" id="current-color-scheme">'
           '.ColorScheme-Background{color:#2f3749;}.ColorScheme-Text{color:#f2f5f8;}</style>')
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{maxw}" height="{y0}" '
            f'viewBox="0 0 {maxw} {y0}">\n{css}\n' + "\n".join(parts) + "\n</svg>\n")


# The taskbar's side margins are 8 px narrower than its 16 px radius: the
# org.lunaria.edgespacer widgets add those 8 px back while the bar floats and
# drop them when it touches a window, so the logo keeps the same distance to
# the bar's edge in both states.
PANEL_SIDE_MARGINS = {"left": 8, "right": 8, "top": 5, "bottom": 5}


def plasma_theme():
    """Plasma style "lunaria": dark slate glass for the taskbar, launcher,
    notifications and tooltips, as in the videos. The "colors" file forces
    these dark colors whatever the app color scheme. Missing elements fall
    back to Breeze."""
    base = "desktoptheme/lunaria"
    meta = {
        "KPlugin": {
            "Id": "lunaria", "Name": "Lunaria",
            "Description": "Floating taskbar and popups in slate glass, inspired by LunariaOS",
            "Authors": [{"Name": "Noam"}], "License": "GPL-2.0-or-later",
            "Version": "2.0", "Category": "",
        },
        "X-Plasma-API-Minimum-Version": "6.0",
    }
    write(f"{base}/metadata.json", json.dumps(meta, indent=2, ensure_ascii=False) + "\n")
    write(f"{base}/colors", scheme_text(SHELL))
    write(f"{base}/plasmarc",
          "[ContrastEffect]\nenabled=true\ncontrast=0.8\nintensity=0.9\nsaturation=1.7\n\n"
          "[BlurBehindEffect]\nenabled=true\n\n[AdaptiveTransparency]\nenabled=true\n")

    def glass(r, op, center=40, border_op=0.09, margins=None):
        return frame_svg([
            {"prefix": "", "fill": "theme", "op": op, "r": r,
             "border": "#FFFFFF", "border_op": border_op if op < 1 else 0,
             "margins": margins or {}},
            {"prefix": "mask", "fill": "#000000", "op": 1, "r": r},
            # an (almost) empty shadow: otherwise Breeze's shadow is used and
            # shows as a grey band under popups that touch the taskbar
            {"prefix": "shadow", "fill": "#000000", "op": 0.002, "r": 2},
        ], center=center)

    # Text fields (KRunner, launcher, popups): a light glass pill. Plasma draws
    # the hover and focus frames outside the base, expanded by their own
    # margins, so they carry a transparent outer band of that width.
    m = 7
    ACCENT = PALETTES["light"]["accent"]
    ring = lambda r, color, op: {"fill": "#FFFFFF", "op": 0, "r": r, "pad": m,
                                 "border": color, "border_op": op,
                                 "margins": {"left": m, "right": m, "top": m, "bottom": m}}
    write(f"{base}/widgets/lineedit.svg", frame_svg([
        {"prefix": "base", "fill": "#FFFFFF", "op": 0.08, "r": 12,
         "border": "#FFFFFF", "border_op": 0.10,
         "margins": {"left": m + 4, "right": m + 4, "top": m, "bottom": m}},
        dict(ring(12, "#FFFFFF", 0.28), prefix="hover"),
        dict(ring(12, ACCENT, 0.95), prefix="focus"),
    ]))
    # Highlights in lists and grids (KRunner, launcher, desktop icons)
    vi = {"left": 6, "right": 6, "top": 4, "bottom": 4}
    write(f"{base}/widgets/viewitem.svg", frame_svg([
        {"prefix": "normal", "fill": "#FFFFFF", "op": 0.06, "r": 10, "margins": vi},
        {"prefix": "hover", "fill": "#FFFFFF", "op": 0.12, "r": 10,
         "border": "#FFFFFF", "border_op": 0.10, "margins": vi},
        {"prefix": "selected", "fill": ACCENT, "op": 0.55, "r": 10,
         "border": "#FFFFFF", "border_op": 0.18, "margins": vi},
        {"prefix": "selected+hover", "fill": ACCENT, "op": 0.70, "r": 10,
         "border": "#FFFFFF", "border_op": 0.22, "margins": vi},
    ]))

    for sub, op in (("", PANEL_OPACITY), ("translucent/", PANEL_OPACITY), ("opaque/", 1.0)):
        dop = DIALOG_OPACITY if op < 1 else 1.0
        write(f"{base}/{sub}widgets/panel-background.svg", glass(16, op, margins=PANEL_SIDE_MARGINS))
        write(f"{base}/{sub}dialogs/background.svg", glass(18, dop, border_op=0.10))
        write(f"{base}/{sub}widgets/tooltip.svg", glass(14, min(dop + 0.12, 1), center=20))
    # Plasma draws popups and tooltips from "solid/" while a window touches
    # the bar (opaque panel). Same glass as in desktop mode, so the popups keep
    # their round corners and their look.
    write(f"{base}/solid/dialogs/background.svg", glass(18, DIALOG_OPACITY, border_op=0.10))
    write(f"{base}/solid/widgets/tooltip.svg", glass(14, DIALOG_OPACITY + 0.12, center=20))
    tasks_svg(base)
    tabbar_svg(base)


def tabbar_svg(base):
    """Highlight behind a panel widget whose popup is open (the launcher
    logo, the pills): the same faint rounded tile as a hovered task, instead
    of Breeze's line along the bar's edge."""
    S, parts, y = 48, [], 0
    for pre in ("active-tab", "south-active-tab", "north-active-tab", "west-active-tab", "east-active-tab"):
        t = lambda name, x, yy, w, h, inner="": parts.append(
            f'<g id="{pre}-{name}"><rect x="{x}" y="{y + yy}" width="{w}" height="{h}" '
            f'fill="#000000" fill-opacity="0.002"/>{inner}</g>')
        t("topleft", 0, 0, 1, 1); t("top", 1, 0, S, 1); t("topright", S + 1, 0, 1, 1)
        t("left", 0, 1, 1, S); t("right", S + 1, 1, 1, S)
        t("bottomleft", 0, S + 1, 1, 1); t("bottom", 1, S + 1, S, 1); t("bottomright", S + 1, S + 1, 1, 1)
        t("center", 1, 1, S, S, f'<rect x="4" y="{y + 4}" width="{S - 6}" height="{S - 6}" rx="11" '
                                f'fill="#FFFFFF" fill-opacity="0.12"/>')
        y += S + 8
    parts.append(f'<rect id="hint-stretch-borders" x="0" y="{y}" width="1" height="1" fill="#000000" fill-opacity="0.002"/>')
    write(f"{base}/widgets/tabbar.svg",
          f'<svg xmlns="http://www.w3.org/2000/svg" width="{S + 2}" height="{y + 2}">\n' + "\n".join(parts) + "\n</svg>\n")


def tasks_svg(base):
    """Task manager items as in LunariaOS: no tile behind the icons, a short
    white bar under the focused app, a small dot under the other running apps,
    a faint rounded tile on hover. Everything is drawn in the frame's centre,
    which KSvg stretches to the task's size (the borders are 1 px and empty),
    so the bar and the dot keep their place under the icon."""
    S = 48                       # design size of one task
    parts, y = [], 0

    def frame(prefix, mark, tile_op):
        nonlocal y
        out = []
        t = lambda name, x, yy, w, h, inner="": out.append(
            f'<g id="{prefix}-{name}"><rect x="{x}" y="{y + yy}" width="{w}" height="{h}" '
            f'fill="#000000" fill-opacity="0.002"/>{inner}</g>')
        t("topleft", 0, 0, 1, 1); t("top", 1, 0, S, 1); t("topright", S + 1, 0, 1, 1)
        t("left", 0, 1, 1, S); t("right", S + 1, 1, 1, S)
        t("bottomleft", 0, S + 1, 1, 1); t("bottom", 1, S + 1, S, 1); t("bottomright", S + 1, S + 1, 1, 1)
        inner = ""
        if tile_op:
            inner += (f'<rect x="2" y="{y + 2}" width="{S - 2}" height="{S - 2}" rx="11" '
                      f'fill="#FFFFFF" fill-opacity="{tile_op}"/>')
        if mark:
            mw, mh, mop = mark
            inner += (f'<rect x="{1 + (S - mw) / 2}" y="{y + S + 1 - mh - 1}" width="{mw}" height="{mh}" '
                      f'rx="{mh / 2}" fill="#FFFFFF" fill-opacity="{mop}"/>')
        t("center", 1, 1, S, S, inner)
        # icon padding: room under the icon for the bar / dot
        for side, m in (("left", 3), ("right", 3), ("top", 2), ("bottom", 6)):
            w, h = (m, 1) if side in ("left", "right") else (1, m)
            out.append(f'<rect id="{prefix}-hint-{side}-margin" x="{S + 6}" y="{y}" width="{w}" height="{h}" '
                       f'fill="#000000" fill-opacity="0.002"/>')
        parts.extend(out)
        y += S + 8

    marks = {"focus": (14, 3, 1.0), "normal": (4, 4, 0.7),
             "minimized": (4, 4, 0.4), "attention": (4, 4, 1.0)}
    frame("hover", None, 0.10)
    for name, mark in marks.items():
        for pre in (name, "south-" + name):
            frame(pre, mark, 0.0)
            frame(pre + "-hover", mark, 0.10)
    frame("south-hover", None, 0.10)
    parts.append(f'<rect id="hint-stretch-borders" x="0" y="{y}" width="1" height="1" fill="#000000" fill-opacity="0.002"/>')
    write(f"{base}/widgets/tasks.svg",
          f'<svg xmlns="http://www.w3.org/2000/svg" width="{S + 20}" height="{y + 2}">\n' + "\n".join(parts) + "\n</svg>\n")


# ----------------------------------------------------------------- Aurorae
# Window opacity shared by the decoration and the Kvantum app style
# (reduce_window_opacity = 100 - 100 * WINDOW_OPACITY): you can make out what
# is under a window, blurred, without the heavy "glassmorphism" look.
# 2026 screenshots: windows are almost opaque, so only a hint of the desktop
# shows through (the title bar gets no blur from KWin, so it is a bit more
# opaque than the app body to keep text behind it unreadable)
WINDOW_OPACITY = 0.93


def aurorae(key):
    p = PALETTES[key]
    name = "Lunaria" if key == "light" else "LunariaDark"
    base = f"aurorae/{name}"
    pad, r = PAD, 18
    # The title bar has the window's own colour, slightly see-through like
    # the app body (Kvantum reduce_window_opacity), with a light rim around
    # the whole window as in the LunariaOS screenshots.
    common = {"fill": p["title_bg"], "op": min(1.0, WINDOW_OPACITY + 0.04), "border": p["title_border"],
              "border_op": p["title_border_op"], "border_w": p["rim"]}
    frames = [
        dict(common, prefix="decoration", r=r, pad=pad, shadow=p["shadow"]),
        dict(common, prefix="decoration-inactive", r=r, pad=pad, shadow=p["shadow_inactive"],
             border_op=p["title_border_op"] * 0.7),
        dict(common, prefix="decoration-maximized", r=1, pad=0, border_op=0),
        dict(common, prefix="decoration-maximized-inactive", r=1, pad=0, border_op=0),
    ]
    write(f"{base}/decoration.svg", frame_svg(frames))

    # LunariaOS groups minimize, maximize and close in one pill. Aurorae
    # draws each button on its own, so each one draws its part of the pill:
    # the first button (minimize) the left cap, maximize the middle, close
    # the right cap; ButtonSpacing=0 joins them. Other buttons are a full
    # small pill of their own.
    BW, BH = 34, 30
    PH = 28                       # pill height
    py = (BH - PH) / 2
    pr = PH / 2
    glyphs = {
        "minimize": '<path d="M12 15 H22" stroke="{c}" stroke-width="2.4" stroke-linecap="round"/>',
        "maximize": '<rect x="11.5" y="9.5" width="11" height="11" rx="2.6" fill="{c}"/>',
        "restore": ('<path d="M14.2 9.2 H21.6 A2.2 2.2 0 0 1 23.8 11.4 V18.8" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"/>'
                    '<rect x="10.2" y="12.6" width="10" height="10" rx="2.4" fill="{c}"/>'),
        "close": '<path d="M12.5 10.5 L21.5 19.5 M21.5 10.5 L12.5 19.5" stroke="{c}" stroke-width="2.4" stroke-linecap="round"/>',
        "alldesktops": '<circle cx="17" cy="15" r="3.4" fill="{c}"/>',
        "keepabove": '<path d="M12.5 17 L17 12.5 L21.5 17" fill="none" stroke="{c}" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/>',
        "keepbelow": '<path d="M12.5 13 L17 17.5 L21.5 13" fill="none" stroke="{c}" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/>',
        "shade": '<path d="M12 12.5 H22 M12 17.5 H22" stroke="{c}" stroke-width="2.2" stroke-linecap="round"/>',
        "help": '<path d="M14.5 12.5 A2.5 2.5 0 1 1 17 15 V16 M17 19 V19.2" fill="none" stroke="{c}" stroke-width="2.2" stroke-linecap="round"/>',
        "menu": '<circle cx="12.5" cy="15" r="1.7" fill="{c}"/><circle cx="17" cy="15" r="1.7" fill="{c}"/><circle cx="21.5" cy="15" r="1.7" fill="{c}"/>',
    }
    part = {"minimize": "left", "maximize": "middle", "restore": "middle", "close": "right"}

    def pill_shape(kind, fill, op, stroke_op):
        side = part.get(kind, "full")
        x0, x1 = 0, BW
        y0, y1 = py, py + PH
        if side == "left":
            d = f"M{x1} {y0} H{pr} A{pr} {pr} 0 0 0 {pr} {y1} H{x1} Z"
        elif side == "right":
            d = f"M{x0} {y0} H{BW - pr} A{pr} {pr} 0 0 1 {BW - pr} {y1} H{x0} Z"
        elif side == "middle":
            d = f"M{x0} {y0} H{x1} V{y1} H{x0} Z"
        else:
            d = f"M{pr} {y0} H{BW - pr} A{pr} {pr} 0 0 1 {BW - pr} {y1} H{pr} A{pr} {pr} 0 0 1 {pr} {y0} Z"
        out = f'<path d="{d}" fill="{fill}" fill-opacity="{op}"/>'
        if stroke_op:
            # hairline along the outside of the pill only (no seam between
            # the buttons): drop the closing edge of the caps
            line = d.replace(" Z", "") if side in ("left", "right", "full") else \
                f"M{x0} {y0} H{x1} M{x0} {y1} H{x1}"
            if side == "left":
                line = f"M{x1} {y0} H{pr} A{pr} {pr} 0 0 0 {pr} {y1} H{x1}"
            elif side == "right":
                line = f"M{x0} {y0} H{BW - pr} A{pr} {pr} 0 0 1 {BW - pr} {y1} H{x0}"
            out += (f'<path d="{line}" fill="none" stroke="{p["pill_border"]}" '
                    f'stroke-opacity="{stroke_op}" stroke-width="1"/>')
        return out

    for kind, g in glyphs.items():
        hov_bg = p["negative"] if kind == "close" else p["btn_hover"]
        hov_fg = "#FFFFFF" if kind == "close" else p["glyph"]
        states = [("active", None, p["glyph"], 1), ("hover", hov_bg, hov_fg, 1),
                  ("pressed", hov_bg, hov_fg, 0.75), ("inactive", None, p["glyph_inactive"], 1),
                  ("deactivated", None, p["glyph_inactive"], 0.4)]
        els = []
        for i, (state, bg, fg, op) in enumerate(states):
            els.append(f'<g id="{state}-center" transform="translate({i*(BW+4)},0)">'
                       f'<rect width="{BW}" height="{BH}" fill="#000000" fill-opacity="0.002"/>')
            els.append(pill_shape(kind, p["pill"], 1, p["pill_border_op"]))
            if bg:
                els.append(f'<circle cx="{BW/2}" cy="{BH/2}" r="{PH/2 - 2}" fill="{bg}" opacity="{op}"/>')
            els.append(f'<g opacity="{op}">' + g.replace("{c}", fg) + '</g>')
            els.append('</g>')
        W = 5 * (BW + 4)
        write(f"{base}/{kind}.svg",
              f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{BH}" viewBox="0 0 {W} {BH}">\n'
              + "\n".join(els) + "\n</svg>\n")

    write(f"{base}/metadata.desktop",
          f"[Desktop Entry]\nName={p['name']}\nComment=Lunaria window decoration\n"
          f"X-KDE-PluginInfo-Author=Noam\nX-KDE-PluginInfo-Name={name}\n"
          f"X-KDE-PluginInfo-Version=2.0\nX-KDE-PluginInfo-License=GPL\n")
    write(f"{base}/{name}rc",
          "[General]\n"
          f"ActiveTextColor={rgb(p['fg'])}\nInactiveTextColor={rgb(p['fg_inactive'])}\n"
          "TitleAlignment=Center\nTitleVerticalAlignment=Center\nAnimation=160\n"
          "UseTextShadow=false\nHaloActive=false\nHaloInactive=false\n"
          "Shadow=true\nDecorationPosition=0\n\n"
          "[Layout]\n"
          f"PaddingTop={pad}\nPaddingBottom={pad}\nPaddingLeft={pad}\nPaddingRight={pad}\n"
          f"BorderLeft={p['rim']}\nBorderRight={p['rim']}\nBorderBottom=" + str(r) + "\n"
          "BorderBottomMaximized=0\n"
          "TitleEdgeTop=9\nTitleEdgeBottom=7\nTitleEdgeLeft=12\nTitleEdgeRight=10\n"
          "TitleEdgeTopMaximized=5\nTitleEdgeBottomMaximized=5\n"
          "TitleEdgeLeftMaximized=8\nTitleEdgeRightMaximized=6\n"
          "TitleBorderLeft=8\nTitleBorderRight=8\n"
          f"TitleHeight={BH}\n"
          f"ButtonWidth={BW}\nButtonHeight={BH}\nButtonSpacing=0\nButtonMarginTop=0\n"
          "ExplicitButtonSpacer=10\n")


# ------------------------------------------------------------------ icon
# Launcher logos (original drawings). They sit on the dark taskbar, so they
# are mostly white with a blue accent. install.sh --logo <name|file> picks one;
# the chosen file is copied to the "lunaria-start" icon.
def logo_head(cx, cy, side=64):
    """SVG header whose viewBox is centred on the logo's optical centre
    (cx, cy), measured from its rendered shape, so it sits centred in the
    taskbar button."""
    x, y = round(cx - side / 2, 2), round(cy - side / 2, 2)
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" '
            f'viewBox="{x} {y} {side} {side}">\n')


LOGOS = {
    # Crescent moon with a four-point star in its opening (default since 1.7,
    # matches the LunariaOS taskbar mark; original drawing)
    "sparkle": logo_head(31.0, 32.0, 56) + '''<defs>
<mask id="c"><rect width="64" height="64" fill="#fff"/><circle cx="44" cy="28" r="16" fill="#000"/></mask>
</defs>
<circle cx="30" cy="32" r="22" fill="#FFFFFF" mask="url(#c)"/>
<path d="M44 21.5 C44.9 28.2 46.3 29.6 53 30.5 C46.3 31.4 44.9 32.8 44 39.5 C43.1 32.8 41.7 31.4 35 30.5 C41.7 29.6 43.1 28.2 44 21.5 Z" fill="#FFFFFF"/>
</svg>
''',
    # Crescent moon crossed by a tilted orbit with a small blue planet
    "orbit": logo_head(31.5, 34.6, 64) + '''<defs>
<linearGradient id="m" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#FFFFFF"/><stop offset="1" stop-color="#C9DEFF"/></linearGradient>
<linearGradient id="o" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#8EC1FF" stop-opacity="0.2"/><stop offset="0.55" stop-color="#8EC1FF"/><stop offset="1" stop-color="#FFFFFF"/></linearGradient>
<mask id="c"><rect width="64" height="64" fill="#fff"/><circle cx="41" cy="24" r="17" fill="#000"/></mask>
</defs>
<circle cx="30" cy="34" r="21" fill="url(#m)" mask="url(#c)"/>
<ellipse cx="32" cy="32" rx="29" ry="9" fill="none" stroke="url(#o)" stroke-width="3" transform="rotate(-24 32 32)"/>
<circle cx="56.5" cy="21.5" r="4.6" fill="#2F7BF5" stroke="#FFFFFF" stroke-width="2"/>
</svg>
''',
    # Thick crescent with a small blue star
    "crescent": logo_head(27.6, 35.0, 60) + '''<defs>
<linearGradient id="m" x1="0" y1="0" x2="0.4" y2="1"><stop offset="0" stop-color="#FFFFFF"/><stop offset="1" stop-color="#B8D4FF"/></linearGradient>
<mask id="c"><rect width="64" height="64" fill="#fff"/><circle cx="43" cy="22" r="19" fill="#000"/></mask>
</defs>
<circle cx="49" cy="15" r="4" fill="#8EC1FF"/>
<circle cx="30" cy="33" r="25" fill="url(#m)" mask="url(#c)"/>
</svg>
''',
    # Glowing ring, blue to white, with a white moon dot on it
    "halo": logo_head(32, 32, 58) + '''<defs>
<linearGradient id="r" x1="0" y1="1" x2="1" y2="0"><stop offset="0" stop-color="#2F7BF5"/><stop offset="0.6" stop-color="#8EC1FF"/><stop offset="1" stop-color="#FFFFFF"/></linearGradient>
</defs>
<circle cx="32" cy="32" r="21" fill="none" stroke="url(#r)" stroke-width="7"/>
<circle cx="47" cy="17" r="7" fill="#FFFFFF"/>
</svg>
''',
    # The 1.x logo: half-filled moon
    "classic": logo_head(32, 32, 56) + '''<circle cx="32" cy="32" r="22" fill="none" stroke="#FFFFFF" stroke-width="4"/>
<path d="M32 10 A22 22 0 0 0 32 54 Z" fill="#FFFFFF"/>
<circle cx="44" cy="22" r="3.2" fill="#8EC1FF"/>
</svg>
''',
}
DEFAULT_LOGO = "sparkle"


def start_icon():
    for name, svg in LOGOS.items():
        write(f"icons/logos/{name}.svg", svg)
    write("icons/lunaria-start.svg", LOGOS[DEFAULT_LOGO])


# ------------------------------------------------------------ wallpapers
FILTERS = '''<filter id="b2"><feGaussianBlur stdDeviation="2"/></filter>
<filter id="b8"><feGaussianBlur stdDeviation="8"/></filter>
<filter id="b30"><feGaussianBlur stdDeviation="30"/></filter>
<filter id="b60"><feGaussianBlur stdDeviation="60"/></filter>
<filter id="b120"><feGaussianBlur stdDeviation="120"/></filter>
<filter id="drop" x="-20%" y="-20%" width="140%" height="160%"><feGaussianBlur in="SourceAlpha" stdDeviation="18"/>
<feOffset dx="0" dy="22"/><feComponentTransfer><feFuncA type="linear" slope="0.25"/></feComponentTransfer>
<feMerge><feMergeNode/><feMergeNode in="SourceGraphic"/></feMerge></filter>'''
W, H = 3840, 2160


def svg_wrap(defs, body):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">\n'
            f'<defs>{FILTERS}{defs}</defs>\n{body}\n</svg>\n')


def wp_halo(dark):
    """Halo: a large blurred blue disc crossed by thin glowing arcs."""
    if dark:
        bg = ("#0B1220", "#0E1B33", "#12305C")
        disc = ("#1E90FF", "#1747D6")
        arc_op = 0.35
    else:
        bg = ("#F2F8FE", "#D8ECFC", "#A9D3FA")
        disc = ("#22A6FF", "#1D5BFF")
        arc_op = 0.9
    cx, cy, R = 2140, 1000, 560
    defs = f'''<linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
<stop offset="0" stop-color="{bg[0]}"/><stop offset="0.55" stop-color="{bg[1]}"/><stop offset="1" stop-color="{bg[2]}"/></linearGradient>
<linearGradient id="disc" x1="0.2" y1="0" x2="0.8" y2="1"><stop offset="0" stop-color="{disc[0]}"/><stop offset="1" stop-color="{disc[1]}"/></linearGradient>
<clipPath id="half"><path d="M0 0 L{W} 0 L{W} 420 Q {cx} {cy-40} 0 {H*0.95} Z"/></clipPath>'''
    body = f'''<rect width="{W}" height="{H}" fill="url(#bg)"/>
<circle cx="{cx-260}" cy="{cy+340}" r="{R*1.5}" fill="{disc[0]}" opacity="{0.18 if not dark else 0.25}" filter="url(#b120)"/>
<circle cx="{cx}" cy="{cy}" r="{R}" fill="url(#disc)" filter="url(#b30)"/>
<g clip-path="url(#half)"><circle cx="{cx+18}" cy="{cy-14}" r="{R}" fill="{disc[0]}" opacity="0.55" filter="url(#b8)"/></g>
<path d="M -100 {H*0.80} C 900 {H*0.62}, 2000 {H*0.30}, {W+100} 360" fill="none" stroke="#FFFFFF" stroke-opacity="{arc_op}" stroke-width="4" filter="url(#b2)"/>
<path d="M {cx-700} {H+50} C {cx-520} {H*0.62}, {cx-200} {cy-180}, {cx+520} {cy-640}" fill="none" stroke="#FFFFFF" stroke-opacity="{arc_op*0.8}" stroke-width="3" filter="url(#b2)"/>'''
    return svg_wrap(defs, body)


def wp_nuages(dark, seed=3):
    """Clouds: pill and round clouds drifting diagonally.
    Morning sky for the day version, deep blue night for the night version."""
    rnd = random.Random(seed)
    if dark:
        bg = ("#0E2440", "#163A63", "#1E4C7E")
        cloud, cloud_hi, op = "#9CC0E6", "#D5E6F8", 0.55
    else:
        bg = ("#3E7BD8", "#8BB3E8", "#F0C9D2")
        cloud, cloud_hi, op = "#CFE3F8", "#FFFFFF", 0.85
    defs = f'''<linearGradient id="bg" x1="0" y1="0" x2="0" y2="1">
<stop offset="0" stop-color="{bg[0]}"/><stop offset="0.6" stop-color="{bg[1]}"/><stop offset="1" stop-color="{bg[2]}"/></linearGradient>
<linearGradient id="cl" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{cloud_hi}"/><stop offset="1" stop-color="{cloud}"/></linearGradient>'''
    shapes = []
    for row in range(5):
        for col in range(6):
            x = col * 760 + (row % 2) * 380 + rnd.uniform(-120, 120)
            y = row * 520 + rnd.uniform(-80, 80) - 100
            s = rnd.uniform(0.7, 1.25)
            if rnd.random() < 0.6:  # pill
                w, h = 420 * s, 150 * s
                shapes.append(f'<rect x="{x:.0f}" y="{y:.0f}" width="{w:.0f}" height="{h:.0f}" rx="{h/2:.0f}" '
                              f'fill="url(#cl)" opacity="{op}" transform="rotate(-38 {x+w/2:.0f} {y+h/2:.0f})" filter="url(#drop)"/>')
            else:  # round cloud
                c = (f'<g transform="translate({x:.0f},{y:.0f}) scale({s:.2f}) rotate(-38 160 90)" opacity="{op}" filter="url(#drop)">'
                     f'<path d="M60 170 A60 60 0 0 1 70 52 A85 85 0 0 1 230 60 A62 62 0 0 1 270 170 Z" fill="url(#cl)"/></g>')
                shapes.append(c)
    streaks = []
    for _ in range(14):
        x, y = rnd.uniform(0, W), rnd.uniform(0, H)
        L = rnd.uniform(300, 700)
        streaks.append(f'<path d="M {x:.0f} {y:.0f} l {L*0.79:.0f} {-L*0.62:.0f}" stroke="#FFFFFF" stroke-opacity="0.35" stroke-width="2.5"/>')
    stars = ""
    if dark:
        stars = "".join(f'<circle cx="{rnd.uniform(0,W):.0f}" cy="{rnd.uniform(0,H):.0f}" r="{rnd.choice([1.5,2,3])}" fill="#FFFFFF" opacity="{rnd.uniform(0.3,0.9):.2f}"/>' for _ in range(160))
    body = f'<rect width="{W}" height="{H}" fill="url(#bg)"/>\n{stars}\n' + "\n".join(streaks) + "\n" + "\n".join(shapes)
    return svg_wrap(defs, body)


def wp_verre():
    """Glass: rounded glass plates glowing orange and blue on black."""
    defs = '''<linearGradient id="o" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#1D4ED8"/><stop offset="0.55" stop-color="#F97316"/><stop offset="1" stop-color="#FDBA74"/></linearGradient>
<linearGradient id="f" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFFFFF" stop-opacity="0.10"/><stop offset="1" stop-color="#FFFFFF" stop-opacity="0.01"/></linearGradient>'''
    plates = []
    for i in range(6):
        x, y = 260 + i * 330, 760 + i * 170
        plates.append(f'<g transform="rotate(-8 {x} {y})">'
                      f'<rect x="{x}" y="{y}" width="2400" height="1100" rx="150" fill="url(#f)"/>'
                      f'<rect x="{x}" y="{y}" width="2400" height="1100" rx="150" fill="none" stroke="url(#o)" stroke-width="14" filter="url(#b30)" opacity="0.9"/>'
                      f'<rect x="{x}" y="{y}" width="2400" height="1100" rx="150" fill="none" stroke="url(#o)" stroke-width="3" opacity="0.95"/></g>')
    body = (f'<rect width="{W}" height="{H}" fill="#05070C"/>'
            f'<circle cx="1500" cy="1500" r="900" fill="#F97316" opacity="0.12" filter="url(#b120)"/>'
            f'<circle cx="700" cy="1200" r="700" fill="#1D4ED8" opacity="0.18" filter="url(#b120)"/>'
            + "".join(plates))
    return svg_wrap(defs, body)


def wp_arc(dark):
    """Arc: the edge of a huge glowing blue disc rising from the bottom of the
    screen, crossed by diagonal beams of light, on a deep blue night sky
    (dark) or a pale morning blue (light). Original drawing in the spirit of
    the LunariaOS 2026 desktops."""
    cx, cy, R = 2350, 3050, 2250          # disc: its top edge crosses the screen at ~800 px
    if dark:
        base = "#01030A"
        blobs = [(250, -250, 1500, "#3340FF", 0.85, 140), (3650, 650, 1350, "#0C58E8", 0.9, 170),
                 (1900, 2100, 900, "#0A2C9E", 0.5, 200)]
        band_op, beam_op = 0.92, 0.55
        disc = ("#0A3BD0", "#1E6BFF", "#3FA6FF", "#7DD8FF")
        rim, glow = "#FFFFFF", "#2E7BFF"
    else:
        base = "#EEF5FE"
        blobs = [(250, -250, 1500, "#FFFFFF", 0.9, 140), (3650, 650, 1350, "#CFE4FD", 0.9, 170),
                 (1900, 2100, 900, "#BFDDFB", 0.5, 200)]
        band_op, beam_op = 0.0, 0.55
        disc = ("#D2E7FD", "#BFDDFB", "#A9D2FA", "#8EC5F8")
        rim, glow = "#FFFFFF", "#FFFFFF"
    defs = f'''<linearGradient id="disc" x1="{cx - R * 0.7}" y1="{cy - R}" x2="{cx + R * 0.5}" y2="{cy - R * 0.1}" gradientUnits="userSpaceOnUse">
<stop offset="0" stop-color="{disc[0]}"/><stop offset="0.35" stop-color="{disc[1]}"/><stop offset="0.7" stop-color="{disc[2]}"/><stop offset="1" stop-color="{disc[3]}"/></linearGradient>
<linearGradient id="beam" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#FFFFFF" stop-opacity="0"/><stop offset="0.45" stop-color="#FFFFFF" stop-opacity="1"/><stop offset="1" stop-color="#FFFFFF" stop-opacity="0"/></linearGradient>
<clipPath id="inDisc"><circle cx="{cx}" cy="{cy}" r="{R}"/></clipPath>'''
    body = [f'<rect width="{W}" height="{H}" fill="{base}"/>']
    for x, y, r, c, op, b in blobs:
        body.append(f'<circle cx="{x}" cy="{y}" r="{r}" fill="{c}" opacity="{op}" filter="url(#b120)"/>')
    if band_op:
        # dark diagonal band from the top middle to the bottom left
        body.append(f'<path d="M1350 -200 L2450 -200 L900 2400 L-300 2400 Z" fill="#000000" opacity="{band_op}" filter="url(#b120)"/>')
    # diagonal beams in the sky (top right towards the middle)
    for (x0, w, op) in ((2950, 70, 1.0), (3250, 26, 0.7), (2650, 14, 0.6)):
        body.append(f'<path d="M{x0} -100 L{x0 + w} -100 L{x0 - 1500 + w} 1500 L{x0 - 1500} 1500 Z" fill="url(#beam)" opacity="{beam_op * op}" filter="url(#b8)"/>')
    # the disc, its glow and a bright rim
    body.append(f'<circle cx="{cx}" cy="{cy}" r="{R + 30}" fill="none" stroke="{glow}" stroke-width="90" opacity="0.35" filter="url(#b60)"/>')
    body.append(f'<circle cx="{cx}" cy="{cy}" r="{R}" fill="url(#disc)"/>')
    body.append(f'<g clip-path="url(#inDisc)">'
                f'<path d="M3300 600 L3650 600 L1900 2300 L1450 2300 Z" fill="url(#beam)" opacity="0.45" filter="url(#b60)"/>'
                f'<path d="M2600 700 L2700 700 L1100 2300 L980 2300 Z" fill="#FFFFFF" opacity="0.18" filter="url(#b30)"/>'
                f'<circle cx="{cx}" cy="{cy}" r="{R - 26}" fill="none" stroke="#FFFFFF" stroke-width="10" opacity="0.35" filter="url(#b8)"/></g>')
    body.append(f'<circle cx="{cx}" cy="{cy}" r="{R}" fill="none" stroke="{rim}" stroke-width="5" opacity="0.95" filter="url(#b2)"/>')
    # a thin second arc on the left
    body.append(f'<path d="M -100 1500 C 500 1350, 1100 1500, 1500 1900" fill="none" stroke="#FFFFFF" stroke-opacity="{0.35 if dark else 0.9}" stroke-width="3" filter="url(#b2)"/>')
    return svg_wrap(defs, "\n".join(body))


def wallpapers():
    # One package per image: Plasma picks a package's dark variant from the
    # Plasma style, which is always dark here, so day and night are separate.
    out = {
        "Arc": wp_arc(False), "ArcNight": wp_arc(True),
        "Halo": wp_halo(False), "HaloNight": wp_halo(True),
        "Clouds": wp_nuages(False), "CloudsNight": wp_nuages(True),
        "Glass": wp_verre(),
    }
    names = {"HaloNight": "Halo Night", "CloudsNight": "Clouds Night", "ArcNight": "Arc Night"}
    for name, svg in out.items():
        write(f"tools/wallpaper-src/{name}.svg", svg)
        write(f"wallpapers/Lunaria{name}/metadata.json", json.dumps({
            "KPlugin": {"Id": f"Lunaria{name}", "Name": f"Lunaria {names.get(name, name)}",
                        "Authors": [{"Name": "Noam"}], "License": "CC-BY-SA-4.0"}},
            indent=2, ensure_ascii=False) + "\n")


if __name__ == "__main__":
    color_schemes()
    plasma_theme()
    aurorae("light")
    aurorae("dark")
    start_icon()
    wallpapers()
    print("ok (render wallpaper PNGs from tools/wallpaper-src with tools/render-wallpapers.sh)")

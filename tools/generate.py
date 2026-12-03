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
    "light": {
        "id": "LunariaLight", "name": "Lunaria",
        "window": "#F4F7FB", "view": "#FFFFFF", "alt": "#EEF2F8",
        "button": "#FFFFFF", "header": "#F4F7FB", "tooltip": "#FFFFFF",
        "complementary": "#2F3749",
        "fg": "#1B2430", "fg_inactive": "#6B7787",
        "accent": "#2F7BF5", "hover": "#5B9BF7",
        "link": "#2F7BF5", "visited": "#7B5CF5",
        "negative": "#E5484D", "neutral": "#F5A524", "positive": "#30A46C",
        "sel_bg": "#2F7BF5", "sel_fg": "#FFFFFF",
        "title_bg": "#F4F7FB", "title_border": "#000000", "title_border_op": 0.06,
        "shadow": 0.16, "shadow_inactive": 0.09,
        "glyph": "#111827", "glyph_inactive": "#9AA3AF", "btn_hover": "#E3E8EF",
    },
    "dark": {
        "id": "LunariaDark", "name": "Lunaria Dark",
        "window": "#1C222B", "view": "#161B22", "alt": "#20262F",
        "button": "#262D37", "header": "#1C222B", "tooltip": "#262D37",
        "complementary": "#2F3749",
        "fg": "#E8EDF3", "fg_inactive": "#8B95A3",
        "accent": "#4C8DF7", "hover": "#76A8FA",
        "link": "#6FA3FA", "visited": "#A68CFA",
        "negative": "#F2555A", "neutral": "#F5B340", "positive": "#3DD68C",
        "sel_bg": "#2F7BF5", "sel_fg": "#FFFFFF",
        "title_bg": "#1C222B", "title_border": "#FFFFFF", "title_border_op": 0.07,
        "shadow": 0.45, "shadow_inactive": 0.25,
        "glyph": "#E8EDF3", "glyph_inactive": "#6B7480", "btn_hover": "#2E3642",
    },
}

# "Shell": taskbar, launcher, notifications (always dark)
SHELL = {
    "id": "LunariaShell", "name": "Lunaria Shell",
    "window": "#2F3749", "view": "#283042", "alt": "#363F52",
    "button": "#404A5E", "header": "#2F3749", "tooltip": "#2F3749",
    "complementary": "#2F3749",
    "fg": "#F2F5F8", "fg_inactive": "#A7B0BC",
    "accent": "#5B9BF7", "hover": "#76A8FA",
    "link": "#6FA3FA", "visited": "#A68CFA",
    "negative": "#F2555A", "neutral": "#F5B340", "positive": "#3DD68C",
    "sel_bg": "#2F7BF5", "sel_fg": "#FFFFFF",
    "title_bg": "#2A323D",
}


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
                g.append(f'<path d="{ring(m, sweep, r, r - 1)}" fill="{border}" fill-opacity="{border_op}"/>')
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
                g.append(f'<rect x="{tx}" y="{yy(pad, 1)}" width="{center}" height="1" fill="{border}" fill-opacity="{border_op}"/>')
            g.append('</g>')
            return "\n".join(g)

        def vedge(name, tx, ty, flip):
            xx = (lambda x, w: tx + (S - x - w if flip else x))
            g = [f'<g id="{pid(name)}">']
            for d in layers:
                g.append(f'<rect x="{xx(d, 1)}" y="{ty}" width="1" height="{center}" fill="#000000" fill-opacity="{a(d)}"/>')
            g.append(f'<rect x="{xx(pad, r)}" y="{ty}" width="{r}" height="{center}" {fill_attr} fill-opacity="{f_op}"/>')
            if border_op:
                g.append(f'<rect x="{xx(pad, 1)}" y="{ty}" width="1" height="{center}" fill="{border}" fill-opacity="{border_op}"/>')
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
PANEL_SIDE_MARGINS = {"left": 8, "right": 8}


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

    for sub, op in (("", 0.80), ("translucent/", 0.80), ("opaque/", 1.0)):
        write(f"{base}/{sub}widgets/panel-background.svg", glass(16, op, margins=PANEL_SIDE_MARGINS))
        write(f"{base}/{sub}dialogs/background.svg", glass(22, min(op + 0.04, 1)))
        write(f"{base}/{sub}widgets/tooltip.svg", glass(12, min(op + 0.1, 1), center=20))
    # Plasma draws popups and tooltips from "solid/" while a window touches
    # the bar (opaque panel). Same glass as in desktop mode, so the popups keep
    # their round corners and their look.
    write(f"{base}/solid/dialogs/background.svg", glass(22, 0.84))
    write(f"{base}/solid/widgets/tooltip.svg", glass(12, 0.90, center=20))


# ----------------------------------------------------------------- Aurorae
# Window opacity shared by the decoration and the Kvantum app style
# (reduce_window_opacity = 100 - 100 * WINDOW_OPACITY): you can make out what
# is under a window, blurred, without the heavy "glassmorphism" look.
WINDOW_OPACITY = 0.80


def aurorae(key):
    p = PALETTES[key]
    name = "Lunaria" if key == "light" else "LunariaDark"
    base = f"aurorae/{name}"
    pad, r = PAD, 14
    # slightly see-through, like the app body (Kvantum reduce_window_opacity)
    common = {"fill": p["title_bg"], "op": WINDOW_OPACITY, "border": p["title_border"],
              "border_op": p["title_border_op"]}
    frames = [
        dict(common, prefix="decoration", r=r, pad=pad, shadow=p["shadow"]),
        dict(common, prefix="decoration-inactive", r=r, pad=pad, shadow=p["shadow_inactive"]),
        dict(common, prefix="decoration-maximized", r=1, pad=0, border_op=0),
        dict(common, prefix="decoration-maximized-inactive", r=1, pad=0, border_op=0),
    ]
    write(f"{base}/decoration.svg", frame_svg(frames))

    # Monochrome buttons as in the videos: dash, filled rounded square, cross.
    # On hover: light grey pill (red for close). Aurorae reads buttons as
    # frames, so each state is named "<state>-center".
    BW, BH = 28, 24
    glyphs = {
        "minimize": '<path d="M9 12 H19" stroke="{c}" stroke-width="2.2" stroke-linecap="round"/>',
        "maximize": '<rect x="9" y="7" width="10" height="10" rx="2.6" fill="{c}"/>',
        "restore": ('<rect x="8" y="9" width="9" height="9" rx="2.4" fill="{c}" opacity="0.35"/>'
                    '<rect x="11" y="6" width="9" height="9" rx="2.4" fill="{c}"/>'),
        "close": '<path d="M9.5 7.5 L18.5 16.5 M18.5 7.5 L9.5 16.5" stroke="{c}" stroke-width="2.2" stroke-linecap="round"/>',
        "alldesktops": '<circle cx="14" cy="12" r="3.2" fill="{c}"/>',
        "keepabove": '<path d="M9.5 14 L14 9.5 L18.5 14" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>',
        "keepbelow": '<path d="M9.5 10 L14 14.5 L18.5 10" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>',
        "shade": '<path d="M9 9.5 H19 M9 14.5 H19" stroke="{c}" stroke-width="2" stroke-linecap="round"/>',
        "help": '<path d="M11.5 9.5 A2.5 2.5 0 1 1 14 12 V13 M14 16 V16.2" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"/>',
        "menu": '<circle cx="9.5" cy="12" r="1.6" fill="{c}"/><circle cx="14" cy="12" r="1.6" fill="{c}"/><circle cx="18.5" cy="12" r="1.6" fill="{c}"/>',
    }
    for kind, g in glyphs.items():
        hov_bg = p["negative"] if kind == "close" else p["btn_hover"]
        hov_fg = "#FFFFFF" if kind == "close" else p["glyph"]
        states = [("active", None, p["glyph"], 1), ("hover", hov_bg, hov_fg, 1),
                  ("pressed", hov_bg, hov_fg, 0.75), ("inactive", None, p["glyph_inactive"], 1),
                  ("deactivated", None, p["glyph_inactive"], 0.4)]
        els = []
        for i, (state, bg, fg, op) in enumerate(states):
            els.append(f'<g id="{state}-center" transform="translate({i*(BW+4)},0)" opacity="{op}">'
                       f'<rect width="{BW}" height="{BH}" fill="none" opacity="0"/>')
            if bg:
                els.append(f'<rect x="1" y="0" width="{BW-2}" height="{BH}" rx="8" fill="{bg}"/>')
            els.append(g.replace("{c}", fg))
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
          "BorderLeft=0\nBorderRight=0\nBorderBottom=" + str(r) + "\n"
          "BorderBottomMaximized=0\n"
          "TitleEdgeTop=10\nTitleEdgeBottom=8\nTitleEdgeLeft=14\nTitleEdgeRight=12\n"
          "TitleEdgeTopMaximized=6\nTitleEdgeBottomMaximized=6\n"
          "TitleEdgeLeftMaximized=10\nTitleEdgeRightMaximized=8\n"
          "TitleBorderLeft=8\nTitleBorderRight=8\nTitleHeight=24\n"
          f"ButtonWidth={BW}\nButtonHeight={BH}\nButtonSpacing=4\nButtonMarginTop=0\n"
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
DEFAULT_LOGO = "orbit"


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


def wallpapers():
    # One package per image: Plasma picks a package's dark variant from the
    # Plasma style, which is always dark here, so day and night are separate.
    out = {
        "Halo": wp_halo(False), "HaloNight": wp_halo(True),
        "Clouds": wp_nuages(False), "CloudsNight": wp_nuages(True),
        "Glass": wp_verre(),
    }
    names = {"HaloNight": "Halo Night", "CloudsNight": "Clouds Night"}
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

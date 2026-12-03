#!/usr/bin/env python3
"""Génère les fichiers du thème Lunaria (couleurs, style Plasma, décorations
de fenêtre Aurorae, icône du lanceur, fonds d'écran) depuis une seule palette.

Style calé sur les vidéos de référence de LunariaOS (dossier lunaria-reference) :
- applis claires, presque blanches, coins très arrondis, grandes ombres douces ;
- accent bleu vif ;
- barre des tâches flottante en bas et popups (lanceur, notifications) en
  verre ardoise sombre ;
- boutons de fenêtre monochromes : tiret, carré plein arrondi, croix.

Usage : python3 tools/generate.py   puis relancer ./install.sh
"""
import json
import os
import random

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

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

# « Coquille » : barre des tâches, lanceur, notifications (toujours sombres)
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
    """Construit un SVG contenant un ou plusieurs cadres 9-parties
    (topleft, top, topright, left, center, right, bottomleft, bottom,
    bottomright). Chaque cadre est un dict :
      prefix, fill, op, r (rayon), pad (marge d'ombre), shadow (opacité max),
      border, border_op.
    L'ombre est dessinée en anneaux concentriques car QtSvg ne gère pas les
    filtres de flou."""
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

        def corner(name, tx, ty, rot):
            g = [f'<g id="{pid(name)}" transform="translate({tx},{ty})">',
                 f'<rect width="{S}" height="{S}" fill="none" opacity="0"/>',
                 f'<g transform="rotate({rot} {S/2} {S/2})">']
            for d in layers:
                rad = S - d - 0.5
                g.append(f'<path d="M {S} {d+0.5} A {rad} {rad} 0 0 0 {d+0.5} {S}" fill="none" '
                         f'stroke="#000000" stroke-opacity="{a(d)}" stroke-width="1"/>')
            g.append(f'<path d="M {S} {pad} A {r} {r} 0 0 0 {pad} {S} L {S} {S} Z" '
                     f'{fill_attr} fill-opacity="{f_op}"/>')
            if border_op:
                br = r - 0.5
                g.append(f'<path d="M {S} {pad+0.5} A {br} {br} 0 0 0 {pad+0.5} {S}" fill="none" '
                         f'stroke="{border}" stroke-opacity="{border_op}" stroke-width="1"/>')
            g += ['</g>', '</g>']
            return "\n".join(g)

        def hedge(name, tx, ty, flip):
            g = [f'<g id="{pid(name)}" transform="translate({tx},{ty})">',
                 f'<rect width="{center}" height="{S}" fill="none" opacity="0"/>',
                 f'<g transform="matrix(1 0 0 {-1 if flip else 1} 0 {S if flip else 0})">']
            for d in layers:
                g.append(f'<rect x="0" y="{d}" width="{center}" height="1" fill="#000000" fill-opacity="{a(d)}"/>')
            g.append(f'<rect x="0" y="{pad}" width="{center}" height="{r}" {fill_attr} fill-opacity="{f_op}"/>')
            if border_op:
                g.append(f'<rect x="0" y="{pad}" width="{center}" height="1" fill="{border}" fill-opacity="{border_op}"/>')
            g += ['</g>', '</g>']
            return "\n".join(g)

        def vedge(name, tx, ty, flip):
            g = [f'<g id="{pid(name)}" transform="translate({tx},{ty})">',
                 f'<rect width="{S}" height="{center}" fill="none" opacity="0"/>',
                 f'<g transform="matrix({-1 if flip else 1} 0 0 1 {S if flip else 0} 0)">']
            for d in layers:
                g.append(f'<rect x="{d}" y="0" width="1" height="{center}" fill="#000000" fill-opacity="{a(d)}"/>')
            g.append(f'<rect x="{pad}" y="0" width="{r}" height="{center}" {fill_attr} fill-opacity="{f_op}"/>')
            if border_op:
                g.append(f'<rect x="{pad}" y="0" width="1" height="{center}" fill="{border}" fill-opacity="{border_op}"/>')
            g += ['</g>', '</g>']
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
        y0 += W + 20

    css = ('<style type="text/css" id="current-color-scheme">'
           '.ColorScheme-Background{color:#2f3749;}.ColorScheme-Text{color:#f2f5f8;}</style>')
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{maxw}" height="{y0}" '
            f'viewBox="0 0 {maxw} {y0}">\n{css}\n' + "\n".join(parts) + "\n</svg>\n")


def plasma_theme():
    """Style Plasma « lunaria » : verre ardoise sombre pour la barre, le
    lanceur, les notifications et les infobulles, comme dans les vidéos.
    Le fichier "colors" force ces couleurs sombres quel que soit le jeu de
    couleurs des applis. Les éléments non fournis retombent sur Breeze."""
    base = "desktoptheme/lunaria"
    meta = {
        "KPlugin": {
            "Id": "lunaria", "Name": "Lunaria",
            "Description": "Barre flottante et popups en verre ardoise, inspirés de LunariaOS",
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

    def glass(r, op, center=40, border_op=0.09):
        return frame_svg([
            {"prefix": "", "fill": "theme", "op": op, "r": r,
             "border": "#FFFFFF", "border_op": border_op if op < 1 else 0},
            {"prefix": "mask", "fill": "#000000", "op": 1, "r": r},
        ], center=center)

    for sub, op in (("", 0.80), ("translucent/", 0.80), ("opaque/", 1.0)):
        write(f"{base}/{sub}widgets/panel-background.svg", glass(16, op))
        write(f"{base}/{sub}dialogs/background.svg", glass(18, min(op + 0.04, 1)))
        write(f"{base}/{sub}widgets/tooltip.svg", glass(12, min(op + 0.1, 1), center=20))


# ----------------------------------------------------------------- Aurorae
def aurorae(key):
    p = PALETTES[key]
    name = "Lunaria" if key == "light" else "LunariaDark"
    base = f"aurorae/{name}"
    pad, r = 28, 16
    common = {"fill": p["title_bg"], "op": 1, "border": p["title_border"],
              "border_op": p["title_border_op"]}
    frames = [
        dict(common, prefix="decoration", r=r, pad=pad, shadow=p["shadow"]),
        dict(common, prefix="decoration-inactive", r=r, pad=pad, shadow=p["shadow_inactive"]),
        dict(common, prefix="decoration-maximized", r=1, pad=0, border_op=0),
        dict(common, prefix="decoration-maximized-inactive", r=1, pad=0, border_op=0),
    ]
    write(f"{base}/decoration.svg", frame_svg(frames))

    # Boutons monochromes comme dans les vidéos : tiret, carré plein arrondi,
    # croix. Au survol : pastille gris clair (rouge pour fermer).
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
            els.append(f'<g id="{state}" transform="translate({i*(BW+4)},0)" opacity="{op}">'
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
          f"[Desktop Entry]\nName={p['name']}\nComment=Décoration de fenêtre Lunaria\n"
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
          "BorderLeft=0\nBorderRight=0\nBorderBottom=0\n"
          "TitleEdgeTop=10\nTitleEdgeBottom=8\nTitleEdgeLeft=14\nTitleEdgeRight=12\n"
          "TitleEdgeTopMaximized=6\nTitleEdgeBottomMaximized=6\n"
          "TitleEdgeLeftMaximized=10\nTitleEdgeRightMaximized=8\n"
          "TitleBorderLeft=8\nTitleBorderRight=8\nTitleHeight=24\n"
          f"ButtonWidth={BW}\nButtonHeight={BH}\nButtonSpacing=4\nButtonMarginTop=0\n"
          "ExplicitButtonSpacer=10\n")


# ------------------------------------------------------------------ icône
def start_icon():
    """Icône du lanceur : une demi-lune (moitié pleine, moitié en contour),
    dessin original, blanc pour ressortir sur la barre sombre."""
    write("icons/lunaria-start.svg", '''<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">
<circle cx="32" cy="32" r="22" fill="none" stroke="#FFFFFF" stroke-width="4"/>
<path d="M32 10 A22 22 0 0 0 32 54 Z" fill="#FFFFFF"/>
<circle cx="44" cy="22" r="3.2" fill="#8EC1FF"/>
</svg>
''')


# ------------------------------------------------------------ fonds d'écran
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
    """« Halo » : grand disque bleu flou traversé de fins arcs lumineux."""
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
    """« Nuages » : nuages en pilule et nuages ronds en diagonale.
    Ciel du matin en clair, nuit bleue en sombre."""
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
            if rnd.random() < 0.6:  # pilule
                w, h = 420 * s, 150 * s
                shapes.append(f'<rect x="{x:.0f}" y="{y:.0f}" width="{w:.0f}" height="{h:.0f}" rx="{h/2:.0f}" '
                              f'fill="url(#cl)" opacity="{op}" transform="rotate(-38 {x+w/2:.0f} {y+h/2:.0f})" filter="url(#drop)"/>')
            else:  # nuage rond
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
    """« Verre » : plaques de verre arrondies qui brillent orange et bleu
    sur fond noir (sombre uniquement, utilisé aussi en clair)."""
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
    out = {
        "Halo": (wp_halo(False), wp_halo(True)),
        "Nuages": (wp_nuages(False), wp_nuages(True)),
        "Verre": (wp_verre(), None),
    }
    for name, (light, dark) in out.items():
        write(f"tools/wallpaper-src/{name}-light.svg", light)
        if dark:
            write(f"tools/wallpaper-src/{name}-dark.svg", dark)
        write(f"wallpapers/Lunaria{name}/metadata.json", json.dumps({
            "KPlugin": {"Id": f"Lunaria{name}", "Name": f"Lunaria {name}",
                        "Authors": [{"Name": "Noam"}], "License": "CC-BY-SA-4.0"}},
            indent=2, ensure_ascii=False) + "\n")


if __name__ == "__main__":
    color_schemes()
    plasma_theme()
    aurorae("light")
    aurorae("dark")
    start_icon()
    wallpapers()
    print("ok (les PNG des fonds se rendent depuis tools/wallpaper-src avec Inkscape ou un navigateur)")

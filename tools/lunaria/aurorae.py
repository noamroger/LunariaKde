"""Window decorations (aurorae/).

Sizes and colours are measured on the LunariaOS screenshots of 2026-12-05. The
theme uses only what both Aurorae engines read: the first one (Plasma 6.0 to
6.5) and "v2" (Plasma 6.6 and later).
"""
from .common import rgb, write
from .tokens import (DURATION, PALETTES, RADIUS, SPACING, WINDOW_OPACITY, WINDOW_RIM,
                     WINDOW_SHADOW)

CENTER = 40                       # stretched part of the frame, any size works
INSET, INSET_BOTTOM = 8, 12       # from the outside of the window to its content

# ---------------------------------------------------------------- frame


def shadow_alpha(d, layers):
    """Darkness of the shadow d pixels away from the window."""
    return sum(op * max(0.0, 1 - d / width) ** power for op, width, power in layers)


def stops(layers, first, size):
    """Gradient stops from the window edge (offset first/size) to the outside."""
    pad = size - first
    out = [f'<stop offset="{first / size:.4f}" stop-color="#000" stop-opacity="{shadow_alpha(0, layers):.4f}"/>']
    for d in range(2, pad + 1, 2):
        out.append(f'<stop offset="{(first + d) / size:.4f}" stop-color="#000" '
                   f'stop-opacity="{shadow_alpha(d, layers):.4f}"/>')
    return "".join(out)


def frame(prefix, y, p, layers):
    """One 9-slice frame: shadow, translucent rim, then the window itself.

    The rim is not drawn over the window colour: KWin's blur shows through it,
    so it takes the tint of what is behind, as in LunariaOS."""
    pad, r, rim = SPACING["window_shadow"], RADIUS["window"], WINDOW_RIM
    S = pad + r                   # size of a corner
    ri = r - rim + 0.5            # the window covers half a pixel of the rim: no gap
    far = S + CENTER
    fill = f'fill="{p["title_bg"]}" fill-opacity="{WINDOW_OPACITY}"'
    rim_fill = f'fill="{p["frame_rim"]}" fill-opacity="{p["frame_rim_op"]}"'
    out = [f'<defs><radialGradient id="{prefix}-round" gradientUnits="userSpaceOnUse" cx="{S}" cy="{S}" r="{S}">'
           + stops(layers, r, S) + '</radialGradient>'
           f'<linearGradient id="{prefix}-straight" gradientUnits="userSpaceOnUse" x1="0" y1="{S}" x2="0" y2="0">'
           + stops(layers, r, S) + '</linearGradient></defs>']

    corner = (f'<path d="M0 0 H{S} V{pad} A{r} {r} 0 0 0 {pad} {S} H0 Z" fill="url(#{prefix}-round)"/>'
              f'<path d="M{S} {pad} A{r} {r} 0 0 0 {pad} {S} H{S - ri + 0.5} A{ri - 0.5} {ri - 0.5} 0 0 1 {S} {S - ri + 0.5} Z" {rim_fill}/>'
              f'<path d="M{S} {S} V{S - ri} A{ri} {ri} 0 0 0 {S - ri} {S} Z" {fill}/>')
    edge = (f'<rect width="{CENTER}" height="{pad}" fill="url(#{prefix}-straight)"/>'
            f'<rect y="{pad}" width="{CENTER}" height="{rim}" {rim_fill}/>'
            f'<rect y="{pad + rim}" width="{CENTER}" height="{r - rim}" {fill}/>')
    end = far + S
    for name, body, move in (
            ("topleft", corner, f"translate(0,{y})"),
            ("topright", corner, f"translate({end},{y}) scale(-1,1)"),
            ("bottomleft", corner, f"translate(0,{y + end}) scale(1,-1)"),
            ("bottomright", corner, f"translate({end},{y + end}) scale(-1,-1)"),
            ("top", edge, f"translate({S},{y})"),
            ("bottom", edge, f"translate({S},{y + end}) scale(1,-1)"),
            ("left", edge, f"matrix(0,1,1,0,0,{y + S})"),
            ("right", edge, f"matrix(0,1,-1,0,{end},{y + S})")):
        out.append(f'<g id="{prefix}-{name}" transform="{move}">{body}</g>')
    out.append(f'<rect id="{prefix}-center" x="{S}" y="{y + S}" width="{CENTER}" height="{CENTER}" {fill}/>')
    return out, y + end + 20


def mask(y):
    """Where KWin blurs behind the frame: the window, without its shadow."""
    pad, r = SPACING["window_shadow"], RADIUS["window"]
    S = pad + r
    end = 2 * S + CENTER
    # a transparent rectangle keeps the size of the slices
    corner = (f'<rect width="{S}" height="{S}" fill="#000" fill-opacity="0"/>'
              f'<path d="M{S} {S} V{pad} A{r} {r} 0 0 0 {pad} {S} Z" fill="#000"/>')
    edge = (f'<rect width="{CENTER}" height="{S}" fill="#000" fill-opacity="0"/>'
            f'<rect y="{pad}" width="{CENTER}" height="{r}" fill="#000"/>')
    out = []
    for name, body, move in (
            ("topleft", corner, f"translate(0,{y})"),
            ("topright", corner, f"translate({end},{y}) scale(-1,1)"),
            ("bottomleft", corner, f"translate(0,{y + end}) scale(1,-1)"),
            ("bottomright", corner, f"translate({end},{y + end}) scale(-1,-1)"),
            ("top", edge, f"translate({S},{y})"),
            ("bottom", edge, f"translate({S},{y + end}) scale(1,-1)"),
            ("left", edge, f"matrix(0,1,1,0,0,{y + S})"),
            ("right", edge, f"matrix(0,1,-1,0,{end},{y + S})")):
        out.append(f'<g id="mask-{name}" transform="{move}">{body}</g>')
    out.append(f'<rect id="mask-center" x="{S}" y="{y + S}" width="{CENTER}" height="{CENTER}" fill="#000"/>')
    return out, y + end + 20


def decoration(p):
    parts, y = [], 0
    for prefix, state in (("decoration", "active"), ("decoration-inactive", "inactive")):
        els, y = frame(prefix, y, p, WINDOW_SHADOW[p["shadow_set"]][state])
        parts += els
    # maximized: the colour of the window from edge to edge, no rim, no shadow
    for prefix in ("decoration-maximized", "decoration-maximized-inactive"):
        parts.append(f'<rect id="{prefix}-center" y="{y}" width="{CENTER}" height="{CENTER}" '
                     f'fill="{p["title_bg"]}" fill-opacity="{WINDOW_OPACITY}"/>')
        y += CENTER + 20
    els, y = mask(y)
    parts += els
    W = 2 * (SPACING["window_shadow"] + RADIUS["window"]) + CENTER
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{y}" viewBox="0 0 {W} {y}">\n'
            + "\n".join(parts) + "\n</svg>\n")


# ---------------------------------------------------------------- buttons
# LunariaOS groups minimize, maximize and close in one pill of 108 x 32, 10 px
# from the top and right edges of the window. Aurorae draws each button on its
# own, so each one draws its part of the pill, and ButtonSpacing=0 joins them.
# The cells are as high as the title bar: easy to hit, and there is room for the
# soft shadow under the pill.
PILL_H = 32
PILL_GAP = 10                     # from the edges of the window
CELL_H = PILL_GAP - WINDOW_RIM + PILL_H + 6
PILL_Y = PILL_GAP - WINDOW_RIM
# width of the cell, centre of the icon in it
CELLS = {"minimize": (35, 16), "maximize": (38, 19), "restore": (38, 19), "close": (35, 19)}
SINGLE = (36, 18)                 # any other button: a round one of its own
SIDE = {"minimize": "left", "maximize": "middle", "restore": "middle", "close": "right"}

# drawn around 0,0
STROKE = 'fill="none" stroke="{c}" stroke-linecap="round" stroke-linejoin="round"'
SQUARES = ('<path d="M-3.4 -8.5 H5.2 A3.3 3.3 0 0 1 8.5 -5.2 V0 A3.1 3.1 0 0 1 5.6 3 V-1.9 '
           'A3.7 3.7 0 0 0 1.9 -5.6 H-3.4 A2.9 2.9 0 0 1 -6.1 -5.6 A3 3 0 0 1 -3.4 -8.5 Z" fill="{c}" fill-opacity="0.5"/>'
           '<rect x="-8.5" y="-3.7" width="12.2" height="12.2" rx="3.4" fill="{c}"/>')
GLYPHS = {
    "minimize": f'<path d="M-4.8 0 H4.8" {STROKE} stroke-width="2.6"/>',
    # two overlapping squares, also when the window is not maximized
    "maximize": SQUARES,
    "restore": SQUARES,
    "close": f'<path d="M-4.9 -4.9 L4.9 4.9 M4.9 -4.9 L-4.9 4.9" {STROKE} stroke-width="2.7"/>',
    "alldesktops": '<circle r="4" fill="{c}"/>',
    "keepabove": f'<path d="M-5 2.5 L0 -2.5 L5 2.5" {STROKE} stroke-width="2.6"/>',
    "keepbelow": f'<path d="M-5 -2.5 L0 2.5 L5 -2.5" {STROKE} stroke-width="2.6"/>',
    "shade": f'<path d="M-5 -3 H5 M-5 3 H5" {STROKE} stroke-width="2.6"/>',
    "help": f'<path d="M-2.8 -3 A2.9 2.9 0 1 1 0 0.2 V1.4 M0 5.2 V5.3" {STROKE} stroke-width="2.4"/>',
    "menu": '<circle cx="-5" r="1.9" fill="{c}"/><circle r="1.9" fill="{c}"/><circle cx="5" r="1.9" fill="{c}"/>',
}


def pill(side, w, top, height, grow=0):
    """Part of the pill in a cell of width w, grow pixels larger outwards."""
    y0, y1, r = top - grow, top + height + grow, height / 2 + grow
    left, right = -grow, w + grow
    if side == "left":
        return f"M{w} {y0} H{left + r} A{r} {r} 0 0 0 {left + r} {y1} H{w} Z"
    if side == "right":
        return f"M0 {y0} H{right - r} A{r} {r} 0 0 1 {right - r} {y1} H0 Z"
    if side == "middle":
        return f"M0 {y0} H{w} V{y1} H0 Z"
    return (f"M{left + r} {y0} H{right - r} A{r} {r} 0 0 1 {right - r} {y1} "
            f"H{left + r} A{r} {r} 0 0 1 {left + r} {y0} Z")


def button(kind, p):
    w, cx = CELLS.get(kind, SINGLE)
    side = SIDE.get(kind, "full")
    cy = PILL_Y + PILL_H / 2
    # room at the outer ends of the pill for its shadow
    lead = 10 if side in ("left", "full") else 0
    tail = PILL_GAP - WINDOW_RIM if side in ("right", "full") else 0
    W = lead + w + tail
    close = kind == "close"
    hover_bg = p["negative"] if close else p["btn_hover"]
    hover_fg = "#FFFFFF" if close else p["glyph"]
    states = [("active", None, p["glyph"], 1), ("hover", hover_bg, hover_fg, 1),
              ("pressed", hover_bg, hover_fg, 0.75), ("inactive", None, p["glyph_unfocused"], 1),
              ("deactivated", None, p["glyph"], 0.3)]
    out = []
    for i, (state, bg, fg, op) in enumerate(states):
        x = i * (W + 4)
        body = [f'<rect x="{-lead}" width="{W}" height="{CELL_H}" fill="#000" fill-opacity="0"/>']
        # soft shadow: rings that add up, darker near the pill, 1 px lower
        for grow in range(5, 0, -1):
            if p["pill_shadow"]:
                body.append(f'<path d="{pill(side, w, PILL_Y + 1, PILL_H, grow)}" fill="#000" '
                            f'fill-opacity="{p["pill_shadow"] / 5:.4f}"/>')
        body.append(f'<path d="{pill(side, w, PILL_Y, PILL_H)}" fill="{p["pill"]}"/>')
        if bg:
            body.append(f'<circle cx="{cx}" cy="{cy}" r="13" fill="{bg}" fill-opacity="{op}"/>')
        body.append(f'<g transform="translate({cx},{cy})" opacity="{op}">{GLYPHS[kind].replace("{c}", fg)}</g>')
        out.append(f'<g id="{state}-center" transform="translate({x + lead},0)">' + "".join(body) + "</g>")
    total = 5 * (W + 4)
    svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{total}" height="{CELL_H}" '
           f'viewBox="0 0 {total} {CELL_H}">\n' + "\n".join(out) + "\n</svg>\n")
    return svg, W


# ---------------------------------------------------------------- theme


def aurorae(key):
    p = PALETTES[key]
    name = "Lunaria" if key == "light" else "LunariaDark"
    base = f"aurorae/{name}"
    pad, rim = SPACING["window_shadow"], WINDOW_RIM
    write(f"{base}/decoration.svg", decoration(p))
    widths = {}
    for kind in GLYPHS:
        svg, widths[kind] = button(kind, p)
        write(f"{base}/{kind}.svg", svg)
    group = widths["minimize"] + widths["maximize"] + widths["close"]

    write(f"{base}/metadata.desktop",
          f"[Desktop Entry]\nName={p['name']}\nComment=Lunaria window decoration\n"
          f"X-KDE-PluginInfo-Author=Noam\nX-KDE-PluginInfo-Name={name}\n"
          f"X-KDE-PluginInfo-Version=3.0\nX-KDE-PluginInfo-License=GPL\n")
    write(f"{base}/{name}rc",
          "[General]\n"
          f"ActiveTextColor={rgb(p['title_fg'])}\nInactiveTextColor={rgb(p['title_fg_inactive'])}\n"
          f"TitleAlignment=Center\nTitleVerticalAlignment=Center\nAnimation={DURATION['hover']}\n"
          "UseTextShadow=false\nHaloActive=false\nHaloInactive=false\n"
          "Shadow=true\nDecorationPosition=0\n\n"
          "[Layout]\n"
          f"PaddingTop={pad}\nPaddingBottom={pad}\nPaddingLeft={pad}\nPaddingRight={pad}\n"
          # KWin does not round the content of the window: with these borders its
          # square corners just touch the inside of the rim. Aurorae clamps them to
          # the border size of kwinrc, "VeryLarge" is the one that allows 8 and 12.
          f"BorderLeft={INSET}\nBorderRight={INSET}\nBorderBottom={INSET_BOTTOM}\n"
          "BorderLeftMaximized=0\nBorderRightMaximized=0\nBorderBottomMaximized=0\n"
          f"TitleEdgeTop={rim}\nTitleEdgeBottom=0\nTitleEdgeLeft={rim}\nTitleEdgeRight={rim}\n"
          "TitleEdgeTopMaximized=0\nTitleEdgeBottomMaximized=0\n"
          "TitleEdgeLeftMaximized=0\nTitleEdgeRightMaximized=0\n"
          "TitleBorderLeft=4\nTitleBorderRight=4\n"
          f"TitleHeight={CELL_H}\n"
          f"ButtonWidth={SINGLE[0] + 16}\nButtonHeight={CELL_H}\nButtonSpacing=0\nButtonMarginTop=0\n"
          f"ButtonWidthMinimize={widths['minimize']}\nButtonWidthMaximizeRestore={widths['maximize']}\n"
          f"ButtonWidthClose={widths['close']}\n"
          # the spacer on the left (ButtonsOnLeft=_) balances the buttons on the right to
          # centre the title. It takes room from the title: 3/4 of the pill leaves enough
          # for the titles of small dialogs, and is within 20 px of the real middle.
          f"ExplicitButtonSpacer={round(group * 0.72)}\n")


def generate():
    aurorae("light")
    aurorae("dark")

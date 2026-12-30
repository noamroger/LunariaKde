"""Plasma style (desktoptheme/lunaria/): the controls and surfaces that stock
widgets are made of. The bar, popups and task manager are in plasma.py.

Colours are stylesheet classes that Plasma fills in from the "colors" file, so
the accent is written nowhere here. A frame is nine elements named
<prefix>-topleft, <prefix>-top... that Plasma stretches; "hint" elements are
invisible, only their size counts.
"""
from .common import write
from .tokens import BUTTON_FILL, BUTTON_RIM, RADIUS, SHELL, WIDGET_OPACITY

BASE = "desktoptheme/lunaria"
GHOST = 'fill="#000000" fill-opacity="0.002"'     # gives an element its size
CSS = ('<style type="text/css" id="current-color-scheme">'
       f'.ColorScheme-Text{{color:{SHELL["fg"]};}}'
       f'.ColorScheme-Background{{color:{SHELL["window"]};}}'
       f'.ColorScheme-Highlight{{color:{SHELL["accent"]};}}'
       f'.ColorScheme-HighlightedText{{color:{SHELL["sel_fg"]};}}'
       f'.ColorScheme-NegativeText{{color:{SHELL["negative"]};}}</style>')

TEXT, GLASS, ACCENT, ON_ACCENT, DANGER, BLACK = (
    "Text", "Background", "Highlight", "HighlightedText", "NegativeText", "#000000")


def paint(color, opacity=1.0):
    if color.startswith("#"):
        return f'fill="{color}" fill-opacity="{opacity}"'
    return f'class="ColorScheme-{color}" fill="currentColor" fill-opacity="{opacity}"'


def pen(color, width, opacity=1.0):
    return (f'class="ColorScheme-{color}" fill="none" stroke="currentColor" stroke-opacity="{opacity}" '
            f'stroke-width="{width}" stroke-linecap="round" stroke-linejoin="round"')


def n(v):
    return f"{v:.3f}".rstrip("0").rstrip(".")


class Sheet:
    """An SVG file whose elements are laid out from top to bottom."""

    def __init__(self):
        self.parts, self.defs, self.y, self.width = [], [], 2, 10

    def _advance(self, w, h):
        self.width = max(self.width, w)
        self.y += h + 4

    def element(self, name, w, h, draw=""):
        """draw: SVG code in a w x h box, or a function of nothing."""
        self.parts.append(f'<g id="{name}"><rect x="0" y="{n(self.y)}" width="{n(w)}" height="{n(h)}" {GHOST}/>'
                          f'<g transform="translate(0 {n(self.y)})">{draw}</g></g>')
        self._advance(w, h)

    def hint(self, name, w, h):
        self.parts.append(f'<rect id="{name}" x="0" y="{n(self.y)}" width="{n(w)}" height="{n(h)}" {GHOST}/>')
        self._advance(w, h)

    def box_hints(self, prefix, kind, sizes):
        """sizes: one number, (horizontal, vertical) or (left, top, right, bottom)"""
        if not isinstance(sizes, tuple):
            sizes = (sizes,) * 4
        if len(sizes) == 2:
            sizes = sizes * 2
        for side, m in zip(("left", "top", "right", "bottom"), sizes):
            m = max(m, 0.001)
            flat = side in ("left", "right")
            self.hint(f"{prefix + '-' if prefix else ''}hint-{side}-{kind}", m if flat else 2, 2 if flat else m)

    def frame(self, prefix, r, fill=None, rim=None, pad=0, shadow=0, margins=None, insets=None, center=24):
        """A rounded rectangle. fill = (color, opacity), rim = (color, opacity,
        width) drawn inside the edge, pad = empty (or shadow) band around it."""
        s, y0 = pad + r, self.y
        if s < 1:
            s = 1
        total = 2 * s + center
        name = lambda part: f"{prefix}-{part}" if prefix else part
        grad = f"shadow{len(self.defs)}"
        stops = lambda start: "".join(
            f'<stop offset="{n(start + (1 - start) * t)}" stop-color="#000000" stop-opacity="{n(shadow * (1 - t) ** 2)}"/>'
            for t in (0, 0.25, 0.5, 0.75, 1))

        def ring(mx, my, outer, inner):
            """Quarter ring around the inner corner (cx, cy) of a corner piece."""
            cx, cy = (0 if mx else s), (0 if my else s)
            dx, dy = (1 if mx else -1), (1 if my else -1)
            sweep = 1 if mx == my else 0
            d = f"M{n(cx + dx * outer)} {n(cy)}A{n(outer)} {n(outer)} 0 0 {sweep} {n(cx)} {n(cy + dy * outer)}"
            if inner <= 0:
                return d + f"L{n(cx)} {n(cy)}Z"
            return d + (f"L{n(cx)} {n(cy + dy * inner)}A{n(inner)} {n(inner)} 0 0 {1 - sweep} "
                        f"{n(cx + dx * inner)} {n(cy)}Z")

        def piece(part, x, y, w, h, shapes):
            self.parts.append(f'<g id="{name(part)}"><rect x="{n(x)}" y="{n(y0 + y)}" width="{n(w)}" height="{n(h)}" {GHOST}/>'
                              f'<g transform="translate({n(x)} {n(y0 + y)})">{"".join(shapes)}</g></g>')

        for part, mx, my in (("topleft", 0, 0), ("topright", 1, 0), ("bottomleft", 0, 1), ("bottomright", 1, 1)):
            shapes = []
            if shadow and pad:
                gid = f"{grad}{part}"
                self.defs.append(f'<radialGradient id="{gid}" gradientUnits="userSpaceOnUse" cx="{0 if mx else n(s)}" '
                                 f'cy="{0 if my else n(s)}" r="{n(s)}">{stops(r / s)}</radialGradient>')
                shapes.append(f'<path d="{ring(mx, my, s, r)}" fill="url(#{gid})"/>')
            if fill and r:
                shapes.append(f'<path d="{ring(mx, my, r, 0)}" {paint(*fill)}/>')
            elif fill and not pad:
                shapes.append(f'<rect width="{n(s)}" height="{n(s)}" {paint(*fill)}/>')
            if rim and r:
                shapes.append(f'<path d="{ring(mx, my, r, r - rim[2])}" {paint(*rim[:2])}/>')
            piece(part, s + center if mx else 0, s + center if my else 0, s, s, shapes)

        for part, vertical, far in (("top", 0, 0), ("bottom", 0, 1), ("left", 1, 0), ("right", 1, 1)):
            def band(start, size, style):
                a = s - start - size if far else start
                x, y, w, h = (a, 0, size, center) if vertical else (0, a, center, size)
                return f'<rect x="{n(x)}" y="{n(y)}" width="{n(w)}" height="{n(h)}" {style}/>'
            shapes = []
            if shadow and pad:
                gid = f"{grad}{part}"
                a, b = (0, pad) if far else (pad, 0)     # from the frame outwards
                if far:
                    a, b = s - pad, s
                line = f'x1="{n(a)}" x2="{n(b)}" y1="0" y2="0"' if vertical else f'x1="0" x2="0" y1="{n(a)}" y2="{n(b)}"'
                self.defs.append(f'<linearGradient id="{gid}" gradientUnits="userSpaceOnUse" {line}>{stops(0)}</linearGradient>')
                shapes.append(band(0, pad, f'fill="url(#{gid})"'))
            if fill:
                shapes.append(band(pad, s - pad, paint(*fill)))
            if rim:
                shapes.append(band(pad, rim[2], paint(*rim[:2])))
            pos = s + center if far else 0
            piece(part, *((pos, s, s, center) if vertical else (s, pos, center, s)), shapes)
        piece("center", s, s, center, center,
              [f'<rect width="{n(center)}" height="{n(center)}" {paint(*fill)}/>'] if fill else [])
        self._advance(total, total)
        if margins is not None:
            self.box_hints(prefix, "margin", margins)
        if insets is not None:
            self.box_hints(prefix, "inset", insets)

    def save(self, *paths):
        defs = f'<defs>{"".join(self.defs)}</defs>\n' if self.defs else ""
        svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{n(self.width + 2)}" height="{n(self.y)}" '
               f'viewBox="0 0 {n(self.width + 2)} {n(self.y)}">\n{CSS}\n{defs}' + "\n".join(self.parts) + "\n</svg>\n")
        for path in paths:
            write(f"{BASE}/{path}.svg", svg)


def circle(cx, cy, r, color, opacity=1.0):
    return f'<circle cx="{n(cx)}" cy="{n(cy)}" r="{n(r)}" {paint(color, opacity)}/>'


def ring(cx, cy, r, width, color, opacity=1.0):
    return f'<circle cx="{n(cx)}" cy="{n(cy)}" r="{n(r - width / 2)}" {pen(color, width, opacity)}/>'


def pill(x, y, w, h, color, opacity=1.0, r=None):
    return (f'<rect x="{n(x)}" y="{n(y)}" width="{n(w)}" height="{n(h)}" '
            f'rx="{n(min(w, h) / 2 if r is None else r)}" {paint(color, opacity)}/>')


def line(d, width, color=TEXT, opacity=1.0):
    return f'<path d="{d}" {pen(color, width, opacity)}/>'


FOCUS_GAP = 3       # the focus ring floats around the control
CHECKED = (ACCENT, 0.80)
RAISED = (TEXT, BUTTON_FILL)
RAISED_RIM = (TEXT, BUTTON_RIM, 1)


def buttons():
    r, m, flat = RADIUS["plasma_button"], (10, 6), (6, 6)
    s = Sheet()
    s.frame("shadow", r, margins=0)
    s.frame("normal", r, RAISED, RAISED_RIM, margins=m)
    s.frame("mask-normal", r, (BLACK, 1))
    s.frame("hover", r, (TEXT, 0.09), (TEXT, 0.16, 1), margins=0)
    s.frame("pressed", r, CHECKED, (TEXT, 0.16, 1), margins=m)
    # flat buttons: nothing until the pointer is on them
    s.frame("toolbutton-hover", RADIUS["plasma_control"], (TEXT, 0.13), margins=flat)
    s.frame("toolbutton-pressed", RADIUS["plasma_control"], CHECKED, margins=flat)
    for prefix, r in (("focus", r), ("toolbutton-focus", RADIUS["plasma_control"])):
        s.frame(prefix, r + FOCUS_GAP, rim=(ACCENT, 1, 2), margins=FOCUS_GAP)
    s.save("widgets/button")

    # round buttons, also the knob of a dial
    s = Sheet()
    for size, prefix in ((32, ""), (24, "24-24-"), (22, "22-22-"), (16, "16-16-")):
        c = size / 2
        s.element(prefix + "normal", size, size, circle(c, c, c, *RAISED) + ring(c, c, c, 1, TEXT, BUTTON_RIM))
        s.element(prefix + "hover", size, size, circle(c, c, c, TEXT, 0.10) + ring(c, c, c, 1, TEXT, 0.30))
        s.element(prefix + "pressed", size, size, circle(c, c, c, ACCENT))
        s.element(prefix + "focus", size, size, ring(c, c, c, 2, ACCENT))
    s.element("shadow", 32, 32)
    s.save("widgets/actionbutton")


def checks():
    s = Sheet()
    s.element("checkbox", 16, 16, pill(0, 0, 16, 16, ACCENT, r=5)
              + line("M4.4 8.3 L7 10.9 L11.7 5.6", 1.9, ON_ACCENT))
    s.element("radiobutton", 16, 16, circle(8, 8, 8, ACCENT) + circle(8, 8, 3, ON_ACCENT))
    s.save("widgets/checkmarks")

    s = Sheet()
    s.hint("hint-size", 16, 16)
    s.element("normal", 16, 16, circle(8, 8, 8, TEXT, 0.10) + ring(8, 8, 8, 1.2, TEXT, 0.40))
    s.element("checked", 16, 16, circle(8, 8, 8, ACCENT))
    s.element("symbol", 6, 6, circle(3, 3, 3, ON_ACCENT))
    s.element("hover", 16, 16, circle(8, 8, 8, TEXT, 0.12))
    s.element("focus", 22, 22, ring(11, 11, 11, 2, ACCENT))
    s.element("shadow", 16, 16)
    s.save("widgets/radiobutton")


def switch():
    """Same shape as GlassSwitch in tools/qml: a white knob inside its track.
    Plasma puts the knob flush with the track, so its element has an empty
    border that makes the gap."""
    h, w, gap = 22, 40, 3
    c = h / 2
    s = Sheet()
    s.hint("hint-bar-size", w, h)
    s.frame("inactive", c, (TEXT, 0.18), center=8)
    s.frame("active", c, (ACCENT, 1), center=8)
    s.element("handle", h, h, circle(c, c, c - gap, TEXT))
    s.element("handle-hover", h, h, circle(c, c, c - gap + 0.8, TEXT))
    s.element("handle-pressed", h, h, circle(c, c, c - gap - 0.8, TEXT))
    s.element("handle-focus", h, h, circle(c, c, c - 0.5, TEXT, 0.35))
    s.element("handle-shadow", h, h)
    s.save("widgets/switch")


def slider():
    """Same shape as GlassSlider in tools/qml: a thick track, a white knob."""
    knob, track, halo = 18, 10, 26
    c, h = knob / 2, halo / 2
    s = Sheet()
    s.hint("hint-handle-size", knob, knob)
    s.frame("groove", track / 2, (TEXT, 0.16), center=8)
    s.frame("groove-highlight", track / 2, (ACCENT, 1), center=8)
    s.defs.append('<radialGradient id="knob"><stop offset="0.66" stop-color="#000000" stop-opacity="0.32"/>'
                  '<stop offset="1" stop-color="#000000" stop-opacity="0"/></radialGradient>')
    for d in ("horizontal", "vertical"):
        s.element(f"{d}-slider-handle", knob, knob, circle(c, c, c, TEXT))
        s.element(f"{d}-slider-shadow", halo, halo, f'<circle cx="{h}" cy="{h}" r="{h}" fill="url(#knob)"/>')
        s.element(f"{d}-slider-hover", halo, halo, ring(h, h, h, 4, TEXT, 0.28))
        s.element(f"{d}-slider-focus", halo, halo, ring(h, h, h, 2, ACCENT))
    s.save("widgets/slider")


def scrollbar():
    """A thin floating thumb: no groove line next to the list."""
    s = Sheet()
    s.hint("hint-scrollbar-size", 6, 6)
    s.frame("slider", 3, (TEXT, 0.26), center=6, insets=3)
    s.frame("mouseover-slider", 3, (TEXT, 0.55), center=6, insets=3)
    for d in ("vertical", "horizontal"):
        s.frame(f"background-{d}", 3, (TEXT, 0.08), center=6, insets=3)
    s.save("widgets/scrollbar")


def meters():
    for d in ("horizontal", "vertical"):
        s = Sheet()
        s.hint("hint-bar-size", 8, 8)
        s.frame("bar-inactive", 4, (TEXT, 0.16), center=8)
        s.frame("bar-active", 4, (ACCENT, 1), center=8)
        s.save(f"widgets/bar_meter_{d}")

    s = Sheet()
    for prefix, size in (("", 36), ("22-22-", 22), ("16-16-", 16)):
        c, w = size / 2, size / 9
        a = c - w / 2 - size / 18
        s.element(prefix + "busywidget", size, size,
                  f'<circle cx="{n(c)}" cy="{n(c)}" r="{n(a)}" {pen(TEXT, n(w), 0.16)}/>'
                  + line(f"M{n(c)} {n(c - a)}A{n(a)} {n(a)} 0 0 1 {n(c + a)} {n(c)}", n(w), ACCENT))
    s.element("stopped", 36, 36, "")
    s.hint("hint-rotation-angle", 6, 6)
    s.save("widgets/busywidget")


def lists():
    r, m = RADIUS["item"], (8, 6)
    s = Sheet()
    # pad: neighbouring rows do not touch
    s.frame("normal", r - 1, pad=1, margins=m)
    s.frame("hover", r - 1, (TEXT, 0.10), pad=1, margins=m)
    s.frame("pressed", r - 1, CHECKED, pad=1, margins=m)
    s.frame("section", r - 1, (TEXT, 0.06), pad=1, margins=m)
    s.element("separator", 24, 1, pill(0, 0, 24, 1, TEXT, 0.10, r=0))
    s.save("widgets/listitem")

    s = Sheet()
    s.element("horizontal-line", 24, 1, pill(0, 0, 24, 1, TEXT, 0.14, r=0))
    s.element("vertical-line", 1, 24, pill(0, 0, 1, 24, TEXT, 0.14, r=0))
    s.save("widgets/line")

    s = Sheet()
    for prefix in ("normal", "hover", "pressed"):
        s.frame(prefix, RADIUS["plasma_control"], {"hover": (TEXT, 0.13), "pressed": CHECKED}.get(prefix), margins=8)
    s.save("widgets/menubaritem")


def surfaces():
    card = RADIUS["card"]
    s = Sheet()
    for prefix, fill in (("plain", 0.05), ("raised", 0.09), ("sunken", 0.05)):
        s.frame(prefix, card, (TEXT, fill), (TEXT, 0.09, 1), margins=8)
    s.save("widgets/frame")

    # popups are one sheet of glass: no band under the title, and only a
    # hairline above the footer, as above the user row of the launcher
    s = Sheet()
    s.frame("header", 6, margins=None)
    y = s.y
    s.frame("footer", 6)
    s.parts = [p.replace('</g></g>', pill(0, 0, 24, 1, TEXT, 0.14, r=0) + '</g></g>') if 'id="footer-top"' in p else p
               for p in s.parts]
    s.box_hints("", "margin", 6)
    s.save("widgets/plasmoidheading")

    s = Sheet()
    s.frame("", card, (TEXT, 0.06), margins=6)
    s.save("widgets/toolbar")

    # Widgets on the desktop, and the menus and dialogs inside popups. Plasma
    # blurs the wallpaper behind "blurred-"; the plain frame has nothing
    # blurred under it, so it is almost opaque.
    r, pad = RADIUS["popup"], 10
    for path, op in (("", 0.96), ("translucent/", 0.96), ("opaque/", 1), ("solid/", 1)):
        s = Sheet()
        args = dict(pad=pad, margins=pad + 8, insets=pad)
        s.frame("", r, (GLASS, op), (TEXT, 0.12, 1), shadow=0.15, **args)
        s.frame("shadow", r, **args)
        if op < 1:
            s.frame("blurred", r, (GLASS, WIDGET_OPACITY), (TEXT, 0.14, 1), shadow=0.15, **args)
            s.frame("blurred-mask", r, (BLACK, 1), pad=pad)
        s.save(f"{path}widgets/background")
    s = Sheet()
    s.frame("", r, (GLASS, 0.40), (TEXT, 0.16, 1), margins=10, insets=0)
    s.frame("shadow", r, margins=0, insets=0)
    s.save("widgets/translucentbackground")

    s = Sheet()
    s.frame("picture", card, (TEXT, 0.92), pad=6, shadow=0.25, margins=9)
    s.frame("picture-selected", card, (TEXT, 0.92), (ACCENT, 1, 3), pad=6, shadow=0.25, margins=9)
    s.frame("focus", card, rim=(ACCENT, 1, 2))
    s.save("widgets/media-delegate")

    s = Sheet()
    s.frame("normal", 4, (TEXT, 0.10), (TEXT, 0.16, 1), center=8)
    s.frame("hover", 4, (TEXT, 0.22), (TEXT, 0.30, 1), center=8)
    s.frame("active", 4, (ACCENT, 0.75), (TEXT, 0.30, 1), center=8)
    s.save("widgets/pager")


def tabs():
    """The selected tab of a tab bar, and the tile behind a panel widget whose
    popup is open. In the bar the tile keeps a gap with the bar's edges."""
    s = Sheet()
    for prefix, pad in (("north-active-tab", 0), ("active-tab", 3), ("south-active-tab", 3),
                        ("west-active-tab", 3), ("east-active-tab", 3)):
        s.frame(prefix, RADIUS["plasma_control"], (TEXT, 0.14), pad=pad, margins=(8, 5))
    s.save("widgets/tabbar")


def symbols():
    s = Sheet()
    for name, d in (("up", "M3 9 L7 5 L11 9"), ("down", "M3 5 L7 9 L11 5"),
                    ("left", "M9 3 L5 7 L9 11"), ("right", "M5 3 L9 7 L5 11")):
        s.element(f"{name}-arrow", 14, 14, line(d, 1.8))
    s.save("widgets/arrows")

    s = Sheet()
    s.element("event", 16, 16, circle(12, 12, 2.5, ACCENT))
    s.save("widgets/calendar")

    # badges on the icons of the desktop: select, unselect, open
    s = Sheet()
    marks = {"add": "M11 6.5V15.5M6.5 11H15.5", "remove": "M6.5 11H15.5", "open": "M11 15.5V6.5M7 10.5L11 6.5L15 10.5"}
    for name, d in marks.items():
        for state, fill in (("normal", (GLASS, 0.85)), ("hover", (ACCENT, 1)), ("pressed", (ACCENT, 0.8))):
            s.element(f"{name}-{state}", 22, 22, circle(11, 11, 10.5, *fill) + ring(11, 11, 10.5, 1, TEXT, 0.35) + line(d, 2))
    s.save("widgets/action-overlays")

    s = Sheet()
    for i, name in enumerate("N NNE NE ENE E ESE SE SSE S SSW SW WSW W WNW NW NNW".split()):
        s.element(name, 22, 22, f'<g transform="rotate({n(i * 22.5)} 11 11)">'
                                f'<path d="M11 19L6 5.5L11 8L16 5.5Z" {paint(TEXT)} /></g>')
    s.save("weather/wind-arrows")


def edit_mode():
    # margins of the bar while it is being edited
    s = Sheet()
    s.element("fill", 4, 4, pill(0, 0, 4, 4, ACCENT, 0.35, r=0))
    for name, d in (("topleft", "M0 0H4L0 4Z"), ("topright", "M0 0H4V4Z"),
                    ("bottomleft", "M0 0L4 4H0Z"), ("bottomright", "M4 0V4H0Z")):
        s.element(name, 4, 4, f'<path d="{d}" {paint(ACCENT, 0.35)}/>')
    s.save("widgets/margins-highlight")

    # ruler shown for a bar of custom length: two handles set the smallest and
    # the largest length (their middle is the edge), a third moves the bar
    s = Sheet()
    s.element("horizontal-centerindicator", 1, 42, pill(0, 0, 1, 42, TEXT, 0.35))
    s.element("vertical-centerindicator", 42, 1, pill(0, 0, 42, 1, TEXT, 0.35))
    for side in ("south", "north", "west", "east"):
        s.frame(side, 1, (GLASS, 0.92))
    along = pill(0, 0, 18, 15, ACCENT, r=5) + line("M5 7.5H13M10 4.5L13 7.5L10 10.5", 1.6, ON_ACCENT)
    back = pill(18, 0, 18, 15, ACCENT, r=5) + line("M31 7.5H23M26 4.5L23 7.5L26 10.5", 1.6, ON_ACCENT)
    down = pill(0, 0, 15, 18, ACCENT, r=5) + line("M7.5 5V13M4.5 10L7.5 13L10.5 10", 1.6, ON_ACCENT)
    up = pill(0, 18, 15, 18, ACCENT, r=5) + line("M7.5 31V23M4.5 26L7.5 23L10.5 26", 1.6, ON_ACCENT)
    tips = {"south": "M6 4H22L14 14Z", "north": "M6 15H22L14 5Z", "east": "M4 6V22L14 14Z", "west": "M15 6V22L5 14Z"}
    for side, tip in tips.items():
        flat = side in ("south", "north")
        w, h = (36, 15) if flat else (15, 36)
        s.element(f"{side}-maxslider", w, h, along if flat else down)
        s.element(f"{side}-minslider", w, h, back if flat else up)
        w, h = (28, 19) if flat else (19, 28)
        s.element(f"{side}-offsetslider", w, h, f'<path d="{tip}" class="ColorScheme-Text" fill="currentColor" '
                                                f'stroke="currentColor" stroke-width="4" stroke-linejoin="round"/>')
    s.save("widgets/containment-controls")


def clock():
    """Analog clock: ticks only, round hands. A hand points down and turns
    around the point at half its width from its top."""
    s = Sheet()
    ticks = "".join(
        f'<g transform="rotate({i * 6} 100 100)">'
        + (pill(98.25, 13, 3.5, 13 if i % 15 == 0 else 9, TEXT, 1 if i % 15 == 0 else 0.65)
           if i % 5 == 0 else circle(100, 15, 0.9, TEXT, 0.35)) + "</g>"
        for i in range(60))
    s.element("ClockFace", 200, 200, circle(100, 100, 97, GLASS, 0.90) + ring(100, 100, 97, 1.5, TEXT, 0.16) + ticks)
    for hand, w, width, length, color in (("Hour", 16, 8, 54, TEXT), ("Minute", 12, 5.5, 80, TEXT),
                                          ("Second", 8, 2, 84, ACCENT)):
        c = w / 2
        s.element(f"{hand}Hand", w, length + c, pill(c - width / 2, c - width / 2, width, length, color))
        s.element(f"{hand}HandShadow", w, length + c, pill(c - width / 2, c - width / 2, width, length, BLACK, 0.18))
    s.element("HandCenterScrew", 12, 12, circle(6, 6, 6, TEXT) + circle(6, 6, 2.5, ACCENT))
    s.element("Glass", 200, 200)
    s.hint("hint-hands-shadow-offset-to-south", 2, 2)
    s.save("widgets/clock")


def notes():
    """Sticky notes: a rounded sheet, slightly lighter at the top."""
    s = Sheet()
    w, h, gap = 588, 566, 14
    sheets = {"white": ("#FFFFFF", "#F1F4F8"), "yellow": ("#FFF0B3", "#FFE48A"), "orange": ("#FFD0A6", "#FFB97D"),
              "red": ("#FFB3B5", "#FF9396"), "pink": ("#FFC9E3", "#FFAAD2"), "green": ("#C5F0D3", "#A2E4B9"),
              "blue": ("#BFDCFF", "#9AC6FF"), "black": ("#1B2835", "#0E1923")}
    box = f'x="{gap}" y="{gap}" width="{w - 2 * gap}" height="{h - 2 * gap}" rx="42"'
    shade = "".join(f'<rect x="{gap - i}" y="{gap - i + 3}" width="{w - 2 * (gap - i)}" height="{h - 2 * (gap - i)}" '
                    f'rx="{42 + i}" fill="#000000" fill-opacity="0.018"/>' for i in range(1, 12))
    for name, (top, bottom) in sheets.items():
        s.defs.append(f'<linearGradient id="{name}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{top}"/>'
                      f'<stop offset="1" stop-color="{bottom}"/></linearGradient>')
        s.element(f"{name}-notes", w, h, f'{shade}<rect {box} fill="url(#{name})"/>')
    for name, fill in (("transluscent", (GLASS, 0.45)), ("translucent", (GLASS, 0.45)), ("translucent-light", (TEXT, 0.45))):
        s.element(f"{name}-notes", w, h, f"<rect {box} {paint(*fill)}/>")
    s.save("widgets/notes")


def timer():
    """Digits of the timer widget, each on its own glass tile."""
    digits = {
        "0": "M44.5 40C31 40 24 54 24 81.5S31 123 44.5 123S65 109 65 81.5S58 40 44.5 40Z",
        "1": "M32 53L48 40V123",
        "2": "M25 60C25 47 33 40 44.5 40S64 47 64 60C64 74 52 84 25 123H65",
        "3": "M26 53C29 45 36 40 44.5 40C56 40 63 48 63 59S55 79 42 79C56 79 65 87 65 100S57 123 44.5 123C35 123 28 118 25 109",
        "4": "M55 123V40L23 100H67",
        "5": "M61 40H31L28 76C32 71 38 69 45 69C57 69 65 80 65 96S57 123 44 123C35 123 28 118 25 110",
        "6": "M56 40C40 50 24 72 24 98C24 114 32 123 44.5 123S65 113 65 98S57 74 44.5 74S24 84 24 98",
        "7": "M24 40H65L38 123",
        "8": "M44.5 40C33 40 27 48 27 58.5S34 78 44.5 78S62 69 62 58.5S56 40 44.5 40ZM44.5 78C32 78 24 87 24 100S32 123 44.5 123S65 113 65 100S57 78 44.5 78Z",
        "9": "M33 123C49 113 65 91 65 65C65 49 57 40 44.5 40S24 50 24 65S32 89 44.5 89S65 79 65 65",
    }
    s = Sheet()
    # "_1" is the version with a shadow under the digits: same drawing
    for suffix in ("", "_1"):
        for name, d in digits.items():
            s.element(name + suffix, 89, 163,
                      pill(3, 8, 83, 147, GLASS, WIDGET_OPACITY, r=20) + line(d, 9))
        for name in ("separator", "separatorB", "separatorC"):
            dots = "" if name == "separatorB" else pill(11.5, 43, 22, 77, GLASS, WIDGET_OPACITY) + circle(22.5, 62, 7, TEXT) + circle(22.5, 101, 7, TEXT)
            s.element(name + suffix, 45, 163, dots)
    s.save("widgets/timer")


def generate():
    for part in (buttons, checks, switch, slider, scrollbar, meters, lists, surfaces, tabs, symbols, edit_mode,
                 clock, notes, timer):
        part()

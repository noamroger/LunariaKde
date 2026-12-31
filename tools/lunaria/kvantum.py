"""Kvantum style of the Qt apps (kvantum/): drawings and settings.

Every element is drawn here from the tokens. Kvantum cuts a widget into nine
slices (four corners, four edges, the middle), each one an SVG group whose
bounding box is stretched over the slice. So:

- only fills, no strokes, in the slices: a stroke grows the bounding box and
  leaves a seam between two slices;
- `cell` gives a corner's size. With "frame.expansion" Kvantum scales the
  corner to half of the expansion (or half of the height, for a pill), whatever
  the frame.* margins are: these only set the space around the text;
- an "expand-NAME-normal" element asks for rounded corners also when the widget
  is higher than its expansion.

Names and states: Kvantum's own "Theme-Making" manual.
"""
from .common import write
from .tokens import PALETTES, RADIUS, SHELL, WINDOW_OPACITY

EDGE = 24          # length of the edge slices in the drawing
MENU_SHADOW = 16
TIP_SHADOW = 8


# ------------------------------------------------------------------ slices
def mix(a, b, t):
    """Colour a with a share t (0 to 1) of colour b."""
    c = [round(int(a[i:i + 2], 16) * (1 - t) + int(b[i:i + 2], 16) * t) for i in (1, 3, 5)]
    return "#%02X%02X%02X" % tuple(c)


def _n(v):
    return f"{v:.3f}".rstrip("0").rstrip(".")


def paint(fill, op=1.0, inset=0, r=None, hole=None):
    """One layer of a frame. inset: a number or (left, top, right, bottom).
    r: corner radius, by default what is left of the cell. hole: width of the
    line, for a hollow layer (a ring)."""
    if not isinstance(inset, tuple):
        inset = (inset,) * 4
    return {"fill": fill, "op": op, "inset": inset, "r": r, "hole": hole}


class Svg:
    def __init__(self):
        self.parts, self.y, self.width = [], 0, 0

    def group(self, name, w, h, body, x=0, y=None):
        """An element whose bounding box is exactly w x h."""
        top = self.y if y is None else y
        self.parts.append(
            f'<g id="{name}" transform="translate({_n(x)} {_n(top)})">'
            f'<rect width="{_n(w)}" height="{_n(h)}" fill="#000000" fill-opacity="0.002"/>{body}</g>')
        self.width = max(self.width, x + w)
        if y is None:
            self.y += h + 4

    def frame(self, name, cell, layers, interior=True):
        """The nine slices of a widget. cell: corner size, or (width, height)."""
        cw, ch = cell if isinstance(cell, tuple) else (cell, cell)
        y0 = self.y
        for v, (oy, h) in {"top": (0, ch), "": (ch, EDGE), "bottom": (ch + EDGE, ch)}.items():
            for u, (ox, w) in {"left": (0, cw), "": (cw, EDGE), "right": (cw + EDGE, cw)}.items():
                part = v + u
                if not part and not interior:
                    continue
                body = "".join(self._slice(v, u, w, h, la) for la in layers)
                self.group(f"{name}-{part}" if part else name, w, h, body, ox, y0 + oy)
        self.y = y0 + 2 * ch + EDGE + 4

    @staticmethod
    def _slice(v, u, w, h, la):
        left, top, right, bottom = la["inset"]
        attr = f'fill="{la["fill"]}" fill-opacity="{_n(la["op"])}"'
        ix = left if u == "left" else right if u == "right" else 0
        iy = top if v == "top" else bottom if v == "bottom" else 0
        hole = la["hole"]

        def rect(x, y, rw, rh):
            # canonical coordinates (top left), mirrored for the other sides
            x = w - x - rw if u == "right" else x
            y = h - y - rh if v == "bottom" else y
            return f'<rect x="{_n(x)}" y="{_n(y)}" width="{_n(rw)}" height="{_n(rh)}" {attr}/>'

        if not (v and u):
            if hole is None:
                return rect(ix, iy, w - ix, h - iy)
            if v:
                return rect(0, iy, w, hole)
            return rect(ix, 0, hole, h) if u else ""

        def pt(x, y):
            return f'{_n(w - x if u == "right" else x)} {_n(h - y if v == "bottom" else y)}'

        sweep = 1 if (u == "left") == (v == "top") else 0
        rx = min(w - ix, la["r"] if la["r"] is not None else w - ix)
        ry = min(h - iy, la["r"] if la["r"] is not None else h - iy)
        d = (f"M {pt(ix, h)} L {pt(ix, iy + ry)} "
             f"A {_n(rx)} {_n(ry)} 0 0 {sweep} {pt(ix + rx, iy)} L {pt(w, iy)} ")
        if hole is None:
            d += f"L {pt(w, h)} Z"
        else:
            a, b = max(rx - hole, 0), max(ry - hole, 0)
            d += (f"L {pt(w, iy + hole)} L {pt(ix + hole + a, iy + hole)} "
                  f"A {_n(a)} {_n(b)} 0 0 {1 - sweep} {pt(ix + hole, iy + hole + b)} L {pt(ix + hole, h)} Z")
        return f'<path d="{d}" {attr}/>'

    def shadowed(self, name, r, pad, layers, strength):
        """Frame with a soft shadow around it (menus, tooltips)."""
        # one ring per pixel, darker towards the frame
        shadow = [paint("#000000", strength * ((i + 1) / pad) ** 2, i, hole=1) for i in range(pad)]
        grown = [dict(la, inset=tuple(v + pad for v in la["inset"])) for la in layers]
        self.frame(f"{name}-shadow", r + pad, shadow + grown, interior=False)
        for side in ("left", "right"):
            self.group(f"{name}-shadow-hint-{side}", pad, 4, "")
        for side in ("top", "bottom"):
            self.group(f"{name}-shadow-hint-{side}", 4, pad, "")
        self.frame(f"{name}-normal", r, layers)

    def icon(self, name, size, body):
        self.group(name, size, size, body)

    def text(self):
        return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{_n(self.width)}" height="{_n(self.y)}" '
                f'viewBox="0 0 {_n(self.width)} {_n(self.y)}">\n' + "\n".join(self.parts) + "\n</svg>\n")


# ------------------------------------------------------------------ glyphs
def line(d, color, op=1.0, w=1.8):
    return (f'<path d="{d}" fill="none" stroke="{color}" stroke-opacity="{_n(op)}" stroke-width="{_n(w)}" '
            f'stroke-linecap="round" stroke-linejoin="round"/>')


def dot(x, y, r, color, op=1.0):
    return f'<circle cx="{_n(x)}" cy="{_n(y)}" r="{_n(r)}" fill="{color}" fill-opacity="{_n(op)}"/>'


def box(x, y, w, h, r, color, op=1.0):
    return (f'<rect x="{_n(x)}" y="{_n(y)}" width="{_n(w)}" height="{_n(h)}" rx="{_n(r)}" '
            f'fill="{color}" fill-opacity="{_n(op)}"/>')


CHEVRON = {"up": "M 4 10 L 8 6 L 12 10", "down": "M 4 6 L 8 10 L 12 6",
           "left": "M 10 4 L 6 8 L 10 12", "right": "M 6 4 L 10 8 L 6 12"}
STATES = {"normal": 0.72, "focused": 1.0, "pressed": 1.0, "toggled": 1.0, "disabled": 0.32}


# ------------------------------------------------------------------ drawings
def drawings(p, view, white_selection=False):
    s = Svg()
    fg, edge = p["fg"], p["ink"]
    accent, fill, tint = p["accent"], p["accent_fill"], p["tint_op"]
    line_op, field_op = p["hairline_op"], p["field_border_op"]
    light = p["id"] == "LunariaLight"
    popup = p["view"] if light else p["button"]
    hover = paint(edge, p["hover_op"])
    R = RADIUS["button"]

    # ---- buttons: raised pills. A soft lower edge instead of a gradient.
    def pill(body, border_op=line_op):
        return [paint(edge, border_op * (0.55 if light else 1)),
                paint(edge, border_op * 0.7 if light else 0, (0, 1, 0, 0)),
                paint(body, 1, (1, 1, 1, 1.6 if light else 1))]

    checked = mix(p["button"], accent, tint)
    pushed = mix(p["btn_hover"], fg, 0.07)
    looks = {"normal": pill(p["button"]), "focused": pill(p["btn_hover"]),
             "pressed": pill(pushed),
             "toggled": [paint(accent, 0.55), paint(checked, 1, 1)]}
    for state, layers in looks.items():
        s.frame(f"button-{state}", R, layers)
    # the button that Enter presses. Kvantum has no text colour for it, so it
    # gets an accent outline and a tint rather than a solid fill
    s.frame("button-default", R, [paint(accent, 0.12, 1), paint(accent, 1, hole=2)])
    s.frame("button-focus", R, [paint(accent, 1, hole=2)])
    s.icon("button-default-indicator", 8, "")
    s.icon("expand-button-normal", 8, box(0, 0, 8, 8, 0, "#000000"))

    # ---- buttons of a toolbar: neighbours share one pill
    s.frame("tbutton-normal", R, pill(p["button"]))
    s.frame("tbutton-focused", R, pill(p["btn_hover"]))
    s.frame("tbutton-pressed", R, pill(pushed))
    s.frame("tbutton-toggled", R, pill(checked))
    s.icon("expand-tbutton-normal", 8, box(0, 0, 8, 8, 0, "#000000"))

    # ---- fields
    f = RADIUS["field"]
    for name in ("lineedit", "combo"):
        body = p["field"] if name == "lineedit" else p["button"]
        s.frame(f"{name}-normal", f, [paint(edge, field_op), paint(body, 1, 1)])
        s.frame(f"{name}-focused", f, [paint(accent, 1), paint(body, 1, 2)] if name == "lineedit"
                else [paint(edge, field_op), paint(p["btn_hover"], 1, 1)])
        s.icon(f"expand-{name}-normal", 8, box(0, 0, 8, 8, 0, "#000000"))
    for state in ("pressed", "toggled"):
        s.frame(f"combo-{state}", f, [paint(accent, 1), paint(p["button"], 1, 2)])
    s.frame("combo-focus", f, [paint(accent, 1, hole=2)])

    # ---- lists
    i = RADIUS["item"]
    s.frame("itemview-normal", i, [])
    s.frame("itemview-focused", i, [hover])
    s.frame("itemview-pressed", i, [paint(fill)])
    # selected without the keyboard focus. KDE's Places panel keeps the normal
    # text colour there: solid blue suits the white text of the dark mode only,
    # and the Kirigami apps, which always write the selected row in white
    s.frame("itemview-toggled", i, [paint(accent, tint) if light and not white_selection else paint(fill)])
    s.icon("expand-itemview-normal", 8, box(0, 0, 8, 8, 0, "#000000"))

    # ---- table headers: flat, a hairline below, a short line between two
    head = mix(p["view"], p["window"], 0.5)
    for state, body in {"normal": head, "focused": p["btn_hover"], "pressed": pushed, "toggled": head}.items():
        s.frame(f"header-{state}", (6, 4), [paint(mix(body, edge, line_op), r=0), paint(body, 1, (0, 0, 0, 1), r=0)])
    s.group("header-separator", 2, 24, box(0.5, 6, 1, 12, 0.5, edge, line_op * 2))

    # ---- cards: group boxes, tab pages; views get their own rounded border
    c = RADIUS["box"]
    for name in ("card", "tabframe"):
        s.frame(f"{name}-normal", c, [paint(edge, line_op), paint(p["card"], 1, 1)])
        s.icon(f"expand-{name}-normal", 8, box(0, 0, 8, 8, 0, "#000000"))
    gap, r = view
    s.frame("common-normal", gap + r, [paint(edge, line_op, gap), paint(p["view"], 1, gap + 1)], interior=False)

    # ---- tabs: pills, the current one raised
    s.frame("tab-normal", R, [])
    s.frame("tab-focused", R, [paint(edge, p["hover_op"], 1)])
    s.frame("tab-toggled", R, pill(p["button"] if light else p["btn_hover"]))
    s.icon("expand-tab-normal", 8, box(0, 0, 8, 8, 0, "#000000"))
    s.group("tab-tear", 2, 20, box(0.5, 4, 1, 12, 0.5, fg, 0.3))
    for state, op in STATES.items():
        back = dot(11, 11, 8, edge, p["hover_op"] * 2) if state in ("focused", "pressed") else ""
        s.icon(f"tab-close-{state}", 22, back + line("M 8 8 L 14 14 M 14 8 L 8 14", fg, op, 1.7))

    # ---- menus and tooltips
    m = RADIUS["menu"]
    s.shadowed("menu", m, MENU_SHADOW,
               [paint(edge, line_op), paint(popup, 0.94, 1)], 0.09 if light else 0.24)
    cell = (12, 7)
    for state in ("normal", "focused", "pressed", "toggled"):
        s.frame(f"menuitem-{state}", cell, [] if state == "normal" else
                [paint(edge, p["hover_op"] * 1.6, (5, 0.5, 5, 0.5), r=7)])
    s.group("menuitem-separator", 24, 9, box(0, 4, 24, 1, 0, edge, line_op))
    for state, op in {"normal": 0.3, "focused": 0.7}.items():
        s.group(f"menuitem-tearoff-{state}", 20, 8, box(4, 3, 12, 2, 1, fg, op))
    tip = SHELL["alt"]
    s.shadowed("tooltip", m, TIP_SHADOW, [paint("#FFFFFF", 0.14), paint(tip, 1, 1)], 0.10 if light else 0.2)

    # ---- bars, docks, windows: one surface, no separating line
    for name in ("menubar", "dock"):
        s.frame(f"{name}-normal", 2, [])
    s.frame("menubaritem-normal", 8, [])
    for state in ("focused", "pressed", "toggled"):
        s.frame(f"menubaritem-{state}", 8, [paint(edge, p["hover_op"] * 1.6)])
    s.icon("expand-menubaritem-normal", 8, box(0, 0, 8, 8, 0, "#000000"))
    s.group("window-normal", 32, 32, box(0, 0, 32, 32, 0, p["window"]))
    s.group("titlebar-normal", 32, 32, box(0, 0, 32, 32, 0, p["window"]))
    s.group("toolbar-handle", 8, 8, "")
    s.group("toolbar-separator", 8, 24, "")
    s.group("splitter-normal", 2, 32, "")
    for state, op in {"normal": 0.0, "focused": 0.35, "pressed": 0.55}.items():
        s.group(f"splitter-grip-{state}", 2, 32, box(0, 0, 2, 32, 1, fg, op) if op else "")
    s.frame("focus", 6, [paint(accent, 1, hole=1.6)], interior=False)

    # ---- scroll bars, sliders, progress bars
    for state, op in {"normal": 0.28, "focused": 0.45, "pressed": 0.6}.items():
        s.frame(f"scrollbarslider-{state}", 5, [paint(fg, op, (2, 2, 2, 2))])
        s.icon(f"grip-{state}", 8, "")
    s.frame("slider-normal", 3, [paint(p["groove"])])
    s.frame("slider-toggled", 3, [paint(accent)])
    s.group("slider-tick-normal", 5, 1, box(1, 0, 3, 1, 0, fg, 0.35))
    for state in ("normal", "focused", "pressed", "disabled"):
        halo = dot(11, 11, 11, accent, 0.22) if state in ("focused", "pressed") else dot(11, 11.8, 9.4, "#000000", 0.10)
        core = p["groove"] if state == "disabled" else accent
        knob = (halo + dot(11, 11, 9, "#000000", 0.14) + dot(11, 11, 8.4, "#FFFFFF")
                + dot(11, 11, 5 if state != "pressed" else 4, core))
        s.icon(f"slidercursor-{state}", 22, knob)
        s.icon(f"slidercursor-tickless-{state}", 22, knob)
    s.frame("progress-normal", 4, [paint(p["groove"])])
    s.frame("progress-pattern-normal", 4, [paint(accent)])
    s.frame("progress-pattern-disabled", 4, [paint(accent, 0.4)])
    for name in ("progress", "progress-pattern"):
        s.icon(f"expand-{name}-normal", 8, box(0, 0, 8, 8, 0, "#000000"))
    s.icon("dial", 64, dot(32, 32, 30, edge, line_op * 1.5) + dot(32, 32, 28.8, p["button"]))
    s.icon("dial-notches", 64, "")
    s.icon("dial-handle", 16, dot(8, 8, 5, accent))
    s.icon("dial-focus", 64, f'<circle cx="32" cy="32" r="29" fill="none" stroke="{accent}" stroke-width="2"/>')

    # ---- check boxes and radio buttons
    for prefix, size, pad in (("", 22, 2), ("menu-", 22, 3), ("item-", 22, 3)):
        w = size - 2 * pad
        mid = size / 2
        for kind, r in (("checkbox", 6 if not prefix else 5), ("radio", w / 2)):
            for state in ("normal", "focused"):
                hot = state == "focused"
                ring = (box(pad, pad, w, w, r, accent if hot else fg, 1 if hot else 0.42)
                        + box(pad + 1.5, pad + 1.5, w - 3, w - 3, r - 1.5, p["field"]))
                solid = (box(pad - 2, pad - 2, w + 4, w + 4, r + 2, accent, 0.25) if hot else "") + box(pad, pad, w, w, r, fill)
                s.icon(f"{prefix}{kind}-{state}", size, ring)
                mark = (line(f"M {mid - 4} {mid + 0.3} L {mid - 1.2} {mid + 3.1} L {mid + 4.2} {mid - 3}", "#FFFFFF", 1, 2.2)
                        if kind == "checkbox" else dot(mid, mid, w / 5, "#FFFFFF"))
                s.icon(f"{prefix}{kind}-checked-{state}", size, solid + mark)
                if kind == "checkbox":
                    s.icon(f"{prefix}{kind}-tristate-{state}", size,
                           solid + line(f"M {mid - 4} {mid} L {mid + 4} {mid}", "#FFFFFF", 1, 2.2))

    # ---- arrows and small signs
    for state, op in STATES.items():
        for side, d in CHEVRON.items():
            s.icon(f"arrow-{side}-{state}", 16, line(d, fg, op))
        s.icon(f"tree-plus-{state}", 16, line(CHEVRON["right"], fg, op))
        s.icon(f"tree-minus-{state}", 16, line(CHEVRON["down"], fg, op))
        for sign, d in {"up": CHEVRON["up"], "down": CHEVRON["down"],
                        "minus": "M 3.5 8 L 12.5 8", "plus": "M 3.5 8 L 12.5 8 M 8 3.5 L 8 12.5"}.items():
            s.icon(f"spin-{sign}-{state}", 16, line(d, fg, op))
        for sign, d in {"close": "M 4.5 4.5 L 11.5 11.5 M 11.5 4.5 L 4.5 11.5", "minimize": "M 4 8 L 12 8",
                        "maximize": "M 4.5 4.5 H 11.5 V 11.5 H 4.5 Z", "restore": "M 4 6.5 H 9.5 V 12 H 4 Z M 6.5 4 H 12 V 9.5",
                        "menu": "M 4 5 H 12 M 4 8 H 12 M 4 11 H 12", "shade": CHEVRON["up"]}.items():
            s.icon(f"mdi-{sign}-{state}", 16, line(d, fg, op))
    s.icon("resize-grip-normal", 13, "")
    return s.text()


# ------------------------------------------------------------------ settings
# apps that draw video or a canvas, or a text on top of everything: no
# transparency behind them
OPAQUE = ("kaffeine,kmplayer,subtitlecomposer,kdenlive,vlc,smplayer,smplayer2,avidemux,avidemux2_qt4,"
          "avidemux3_qt4,avidemux3_qt5,kamoso,QtCreator,VirtualBox,trojita,dragon,digikam,mpv,haruna,celluloid,"
          "obs,krita,gimp,blender,showfoto,gwenview,okular,kwrite,kate,kdevelop,libreoffice,soffice,steam")


def settings(p, view, white_selection=False):
    light = p["id"] == "LunariaLight"
    fg = p["fg"]
    faded = fg + ("99" if light else "8C")   # disabled text
    general = {
        "author": "Noam, drawn by tools/lunaria/kvantum.py",
        "comment": "Lunaria app style: cards, pills, blue accent",
        "x11drag": "menubar_and_primary_toolbar", "alt_mnemonic": "true",
        "left_tabs": "true", "center_doc_tabs": "false", "attach_active_tab": "false", "mirror_doc_tabs": "false",
        "joined_inactive_tabs": "false", "tab_button_extra_margin": 2,
        "group_toolbar_buttons": "true", "toolbar_item_spacing": 0, "toolbar_interior_spacing": 4,
        "toolbar_separator_thickness": 8, "center_toolbar_handle": "true", "toolbutton_style": 0,
        "single_top_toolbar": "true", "merge_menubar_with_toolbar": "true", "menubar_mouse_tracking": "true",
        "composite": "true", "translucent_windows": "true",
        "reduce_window_opacity": round(100 - 100 * WINDOW_OPACITY), "reduce_menu_opacity": 0,
        "blurring": "true", "popup_blurring": "true", "blur_only_active_window": "true",
        "menu_blur_radius": RADIUS["menu"], "tooltip_blur_radius": 0,
        "opaque": OPAQUE,
        "menu_shadow_depth": MENU_SHADOW, "tooltip_shadow_depth": TIP_SHADOW, "shadowless_popup": "false",
        "spread_menuitems": "true", "menu_separator_height": 9, "scrollable_menu": "false",
        "submenu_overlap": 0, "submenu_delay": 150,
        "splitter_width": 2,   # Dolphin cuts the text of its small status bar above 3
        "scroll_width": 10, "scroll_arrows": "false", "scroll_min_extent": 48,
        "scrollbar_in_view": "true", "transient_scrollbar": "true", "transient_groove": "false",
        "slider_width": 6, "slider_handle_width": 22, "slider_handle_length": 22, "tickless_slider_handle_size": 22,
        "check_size": 22,
        "spread_progressbar": "true", "progressbar_thickness": 8, "textless_progressbar": "false",
        "inline_spin_indicators": "true", "vertical_spin_indicators": "false", "spin_button_width": 24,
        "combo_as_lineedit": "true", "combo_menu": "true", "hide_combo_checkboxes": "true", "combo_focus_rect": "false",
        "groupbox_top_label": "true", "tree_branch_line": "false", "fill_rubberband": "false",
        "small_icon_size": 16, "large_icon_size": 32, "button_icon_size": 16, "toolbar_icon_size": 16,
        "layout_spacing": 6, "layout_margin": 9, "dialog_button_layout": 0,
        "animate_states": "true", "button_contents_shift": "false", "click_behavior": 0, "respect_DE": "true",
        "no_window_pattern": "false", "no_inactiveness": "false",
        "contrast": "1.00", "intensity": "1.00", "saturation": "1.00",
    }
    colors = {
        "window.color": p["window"], "base.color": p["view"], "alt.base.color": p["row"],
        "button.color": p["button"], "light.color": "#FFFFFF" if light else "#33383F",
        "mid.light.color": p["alt"] if light else "#24272C", "dark.color": "#C6CED9" if light else "#050608",
        "mid.color": "#DDE3EB" if light else "#2A2E34",
        "highlight.color": p["accent_fill"], "inactive.highlight.color": mix(p["view"], p["accent"], 0.30) if light else p["accent_fill"],
        "text.color": fg, "window.text.color": fg, "button.text.color": fg, "disabled.text.color": faded,
        "tooltip.base.color": SHELL["alt"], "tooltip.text.color": SHELL["fg"],
        "highlight.text.color": p["sel_fg"], "inactive.highlight.text.color": fg,
        "link.color": p["accent_text"], "link.visited.color": p["visited_text"],
        "progress.indicator.text.color": fg,
    }
    hacks = {
        "transparent_ktitle_label": "true", "transparent_menutitle": "true", "transparent_dolphin_view": "false",
        "transparent_pcmanfm_sidepane": "true", "transparent_pcmanfm_view": "false",
        "blur_translucent": "false", "respect_darkness": "true", "kcapacitybar_as_progressbar": "true",
        "force_size_grip": "false", "iconless_pushbutton": "false", "iconless_menu": "false",
        "disabled_icon_opacity": 55, "normal_default_pushbutton": "true", "single_top_toolbar": "true",
        "tint_on_mouseover": 0, "no_selection_tint": "true", "transparent_arrow_button": "true",
        "middle_click_scroll": "false", "opaque_colors": "false", "kinetic_scrolling": "false",
        "scroll_jump_workaround": "true", "style_vertical_toolbars": "false",
    }

    def text(normal=fg, focus=None, press=None, toggle=None):
        return {"text.normal.color": normal, "text.focus.color": focus or normal,
                "text.press.color": press or normal, "text.toggle.color": toggle or normal}

    def frame(name, top, left, bottom=None, right=None):
        return {"frame": "true", "frame.element": name, "interior": "true", "interior.element": name,
                "frame.top": top, "frame.bottom": top if bottom is None else bottom,
                "frame.left": left, "frame.right": left if right is None else right}

    def margins(v, h):
        return {"text.margin.top": v, "text.margin.bottom": v, "text.margin.left": h, "text.margin.right": h}

    def rounded(r):
        return {"frame.expansion": 2 * r}

    pressed = p["sel_fg"]
    button = {"inherits": "PanelButtonCommand"}
    plain = {"frame.expansion": 0}
    sections = {
        "PanelButtonCommand": {
            **frame("button", 5, 9), **margins(2, 5), **rounded(RADIUS["button"]), **text(),
            "focusFrame": "true", "indicator.element": "arrow", "indicator.size": 10,
            "text.shadow": 0, "text.bold": "false", "text.iconspacing": 6},
        "PanelButtonTool": {**button, **frame("button", 5, 7), **margins(1, 1),
                            "text.disabled.color": faded, "focusFrame": "true", "indicator.size": 0},
        "ToolbarButton": {**frame("tbutton", 5, 7), **rounded(RADIUS["button"]), **text(),
                          "indicator.element": "arrow", "indicator.size": 0, "text.disabled.color": faded},
        "Dock": {**button, **frame("dock", 1, 1), **plain},
        "DockTitle": {**button, "frame": "false", "interior": "false", **text(p["fg_muted"], fg), **plain},
        "IndicatorSpinBox": {**button, **frame("lineedit", 5, 6), **margins(2, 2), **rounded(RADIUS["field"]),
                             "indicator.element": "spin", "indicator.size": 11},
        "RadioButton": {**button, "frame": "false", "interior.element": "radio", "focusFrame": "false", "min_height": "+0.3font"},
        "CheckBox": {**button, "frame": "false", "interior.element": "checkbox", "focusFrame": "false", "min_height": "+0.3font"},
        "Focus": {**button, "frame": "true", "frame.element": "focus", "frame.top": 2, "frame.bottom": 2,
                  "frame.left": 2, "frame.right": 2, **rounded(6)},
        "GenericFrame": {**button, **frame("common", sum(view), sum(view)), "interior": "false", **plain},
        "LineEdit": {**button, **frame("lineedit", 5, 6), **margins(2, 4), **rounded(RADIUS["field"])},
        "ToolbarLineEdit": {"frame.element": "lineedit", "interior.element": "lineedit"},
        "DropDownButton": {**button, "indicator.element": "arrow-down"},
        "IndicatorArrow": {"indicator.element": "arrow", "indicator.size": 10},
        "ToolboxTab": {**button, **text()},
        "Tab": {**button, **frame("tab", 5, 9), **margins(1, 4), **rounded(RADIUS["button"]), **text(p["fg_muted"], fg, fg, fg),
                "focusFrame": "false", "indicator.element": "tab", "indicator.size": 22},
        "TabFrame": {**button, **frame("tabframe", 10, 10), **rounded(RADIUS["box"])},
        "TreeExpander": {**button, "indicator.element": "tree", "indicator.size": 11},
        "HeaderSection": {**button, **frame("header", 4, 6, 4, 2), **margins(1, 2), **text(p["fg_muted"], fg, fg, fg),
                          "indicator.size": 10, **plain},
        "SizeGrip": {"indicator.element": "resize-grip"},
        "Toolbar": {**button, **frame("menubar", 0, 4), "indicator.element": "toolbar", "indicator.size": 8,
                    "text.margin": 0, **text(), **plain},
        "Slider": {**button, **frame("slider", 3, 3), "focusFrame": "false", **plain},
        "SliderCursor": {**button, "frame": "false", "interior.element": "slidercursor"},
        "Progressbar": {**button, **frame("progress", 0, 0), "text.margin": 0, **text(), **rounded(4)},
        "ProgressbarContents": {**button, **frame("progress-pattern", 0, 0), **rounded(4)},
        "ItemView": {**button, **frame("itemview", 4, 5), "text.margin.top": 0, "text.margin.bottom": 0,
                     "text.margin.left": 6, "text.margin.right": 6, **text(fg, fg, pressed, pressed if white_selection else fg),
                     "min_height": "+0.4font", **rounded(RADIUS["item"])},
        "Splitter": {**button, "frame": "false", "interior.element": "splitter", "indicator.element": "splitter-grip",
                     "indicator.size": 32},
        "Scrollbar": {**button, "indicator.element": "arrow", "indicator.size": 10},
        "ScrollbarSlider": {**button, **frame("scrollbarslider", 5, 5), "indicator.element": "grip", "indicator.size": 8, **plain},
        "ScrollbarGroove": {**button, "frame": "false", "interior": "false"},
        "Menu": {**button, **frame("menu", RADIUS["menu"], RADIUS["menu"]), **text(), **plain},
        "MenuItem": {**button, **frame("menuitem", 7, 12), **margins(0, 4), **text(), **plain,
                     "indicator.element": "menuitem", "indicator.size": 10},
        "MenuBar": {**button, **frame("menubar", 0, 4), **text(), **plain},
        "MenuBarItem": {**button, **frame("menubaritem", 3, 5), **margins(1, 4), **text(), **rounded(8)},
        "TitleBar": {**button, "frame": "false", **margins(2, 2), "interior.element": "titlebar",
                     "indicator.element": "mdi", "indicator.size": 16, **text(p["fg_muted"], fg), **plain},
        "ComboBox": {**button, **frame("combo", 5, 6), **margins(2, 4), **rounded(RADIUS["field"]), **text()},
        "GroupBox": {**button, **frame("card", 10, 10), "text.margin": 0, **text(), "focusFrame": "false",
                     **rounded(RADIUS["box"])},
        "TabBarFrame": {"inherits": "GenericFrame", "frame": "false", "interior": "false"},
        "ToolTip": {"inherits": "GenericFrame", **frame("tooltip", RADIUS["menu"], RADIUS["menu"]),
                    "text.margin": 0, **text(SHELL["fg"]), **plain},
        "StatusBar": {"inherits": "GenericFrame", "frame": "false", "interior": "false"},
        "Window": {"interior": "true", "interior.element": "window", "frame": "false"},
    }
    groups = {"%General": general, "GeneralColors": colors, "Hacks": hacks, **sections}
    return "\n".join(f"[{name}]\n" + "".join(f"{k}={v}\n" for k, v in keys.items()) for name, keys in groups.items())


# Border of the lists and other views: (margin around it, corner radius). The
# content starts after both, and every small frame of an app loses that much:
# above 4 px the swatches of the color dialog shrink to dashes. Dolphin has its
# own variant (install.d/30-app-style.sh), where the files get a real card, and
# the Kirigami apps have one for the selected row of their lists.
VIEWS = {"KvLunaria": (0, 4), "KvLunariaFiles": (5, 12), "KvLunariaKirigami": (0, 4)}


def generate():
    for base, view in VIEWS.items():
        for p, suffix in ((PALETTES["light"], ""), (PALETTES["dark"], "Dark")):
            name = base + suffix
            white = base == "KvLunariaKirigami"
            write(f"kvantum/{name}/{name}.svg", drawings(p, view, white))
            write(f"kvantum/{name}/{name}.kvconfig", settings(p, view, white))

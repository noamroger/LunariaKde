"""Plasma style (desktoptheme/lunaria/): bar, popups, tooltips, task manager."""
import json

from .colors import scheme_text
from .common import frame_svg, write
from .tokens import DIALOG_OPACITY, PALETTES, PANEL_OPACITY, RADIUS, SHELL

# The taskbar's side margins are 8 px narrower than its 16 px radius: the
# org.lunaria.edgespacer widgets add those 8 px back while the bar floats and
# drop them when it touches a window, so the logo keeps the same distance to
# the bar's edge in both states.
PANEL_SIDE_MARGINS = {"left": 8, "right": 8, "top": 5, "bottom": 5}


def generate():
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
        {"prefix": "base", "fill": "#FFFFFF", "op": 0.08, "r": RADIUS["field"],
         "border": "#FFFFFF", "border_op": 0.10,
         "margins": {"left": m + 4, "right": m + 4, "top": m, "bottom": m}},
        dict(ring(RADIUS["field"], "#FFFFFF", 0.28), prefix="hover"),
        dict(ring(RADIUS["field"], ACCENT, 0.95), prefix="focus"),
    ]))
    # Highlights in lists and grids (KRunner, launcher, desktop icons)
    vi = {"left": 6, "right": 6, "top": 4, "bottom": 4}
    write(f"{base}/widgets/viewitem.svg", frame_svg([
        {"prefix": "normal", "fill": "#FFFFFF", "op": 0.06, "r": RADIUS["item"], "margins": vi},
        {"prefix": "hover", "fill": "#FFFFFF", "op": 0.12, "r": RADIUS["item"],
         "border": "#FFFFFF", "border_op": 0.10, "margins": vi},
        {"prefix": "selected", "fill": ACCENT, "op": 0.55, "r": RADIUS["item"],
         "border": "#FFFFFF", "border_op": 0.18, "margins": vi},
        {"prefix": "selected+hover", "fill": ACCENT, "op": 0.70, "r": RADIUS["item"],
         "border": "#FFFFFF", "border_op": 0.22, "margins": vi},
    ]))

    for sub, op in (("", PANEL_OPACITY), ("translucent/", PANEL_OPACITY), ("opaque/", 1.0)):
        dop = DIALOG_OPACITY if op < 1 else 1.0
        write(f"{base}/{sub}widgets/panel-background.svg", glass(RADIUS["panel"], op, margins=PANEL_SIDE_MARGINS))
        write(f"{base}/{sub}dialogs/background.svg", glass(RADIUS["popup"], dop, border_op=0.10))
        write(f"{base}/{sub}widgets/tooltip.svg", glass(RADIUS["tooltip"], min(dop + 0.12, 1), center=20))
    # Plasma draws popups and tooltips from "solid/" while a window touches
    # the bar (opaque panel). Same glass as in desktop mode, so the popups keep
    # their round corners and their look.
    write(f"{base}/solid/dialogs/background.svg", glass(RADIUS["popup"], DIALOG_OPACITY, border_op=0.10))
    write(f"{base}/solid/widgets/tooltip.svg", glass(RADIUS["tooltip"], DIALOG_OPACITY + 0.12, center=20))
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

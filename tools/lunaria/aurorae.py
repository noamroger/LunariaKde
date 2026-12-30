"""Window decorations (aurorae/)."""
from .common import frame_svg, rgb, write
from .tokens import PALETTES, RADIUS, SPACING, WINDOW_OPACITY


def aurorae(key):
    p = PALETTES[key]
    name = "Lunaria" if key == "light" else "LunariaDark"
    base = f"aurorae/{name}"
    pad, r = SPACING["shadow"], RADIUS["window"]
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


def generate():
    aurorae("light")
    aurorae("dark")

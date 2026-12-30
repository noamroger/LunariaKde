"""Helpers shared by the generators."""
import os

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))


def rgb(h):
    h = h.lstrip("#")
    return ",".join(str(int(h[i:i + 2], 16)) for i in (0, 2, 4))


def write(rel, text):
    path = os.path.join(ROOT, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)


def read(rel):
    with open(os.path.join(ROOT, rel), encoding="utf-8") as f:
        return f.read()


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

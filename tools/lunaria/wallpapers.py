"""Wallpaper sources (tools/wallpaper-src/), packages (wallpapers/) and the list
of sets the dynamic wallpaper offers. The pictures are rendered from the
sources by tools/render-wallpapers.sh.

A set has four pictures. The dynamic wallpaper (wallpaper-plugin/) shows
    light version:  day       evening   night
    dark version:   night     evening   midnight
so the dark version never turns pale. Each picture is also a package of its
own, to be picked as a fixed wallpaper."""
import json
import math
import random

from .common import write

PNG = "ArcNight"        # install.d/60-session.sh copies this one; the others are JPEG
PHASES = ("day", "evening", "night", "midnight")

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


def stars(rnd, n, y_max=H, op=(0.25, 0.9)):
    return "".join(f'<circle cx="{rnd.uniform(0, W):.0f}" cy="{rnd.uniform(0, y_max):.0f}" r="{rnd.choice([1.5, 2, 2, 3])}" '
                   f'fill="#FFFFFF" opacity="{rnd.uniform(*op):.2f}"/>' for _ in range(n))


def stops(colors):
    n = len(colors) - 1
    return "".join(f'<stop offset="{i / n:.3f}" stop-color="{c}"/>' for i, c in enumerate(colors))


def wp_halo(phase):
    """Halo: a large blurred blue disc crossed by thin glowing arcs."""
    bg, disc, arc_op, glow_op = {
        "day": (("#F2F8FE", "#D8ECFC", "#A9D3FA"), ("#22A6FF", "#1D5BFF"), 0.9, 0.18),
        "evening": (("#241A4A", "#7A3F86", "#F2A07C"), ("#FFC38A", "#F0527A"), 0.6, 0.35),
        "night": (("#0B1220", "#0E1B33", "#12305C"), ("#1E90FF", "#1747D6"), 0.35, 0.25),
        "midnight": (("#02040B", "#040A18", "#08183A"), ("#16377F", "#071A4C"), 0.3, 0.22),
    }[phase]
    cx, cy, R = 2140, 1000, 560
    defs = f'''<linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
<stop offset="0" stop-color="{bg[0]}"/><stop offset="0.55" stop-color="{bg[1]}"/><stop offset="1" stop-color="{bg[2]}"/></linearGradient>
<linearGradient id="disc" x1="0.2" y1="0" x2="0.8" y2="1"><stop offset="0" stop-color="{disc[0]}"/><stop offset="1" stop-color="{disc[1]}"/></linearGradient>
<clipPath id="half"><path d="M0 0 L{W} 0 L{W} 420 Q {cx} {cy-40} 0 {H*0.95} Z"/></clipPath>'''
    body = f'''<rect width="{W}" height="{H}" fill="url(#bg)"/>
<circle cx="{cx-260}" cy="{cy+340}" r="{R*1.5}" fill="{disc[0]}" opacity="{glow_op}" filter="url(#b120)"/>
<circle cx="{cx}" cy="{cy}" r="{R}" fill="url(#disc)" filter="url(#b30)"/>
<g clip-path="url(#half)"><circle cx="{cx+18}" cy="{cy-14}" r="{R}" fill="{disc[0]}" opacity="0.55" filter="url(#b8)"/></g>
<path d="M -100 {H*0.80} C 900 {H*0.62}, 2000 {H*0.30}, {W+100} 360" fill="none" stroke="#FFFFFF" stroke-opacity="{arc_op}" stroke-width="4" filter="url(#b2)"/>
<path d="M {cx-700} {H+50} C {cx-520} {H*0.62}, {cx-200} {cy-180}, {cx+520} {cy-640}" fill="none" stroke="#FFFFFF" stroke-opacity="{arc_op*0.8}" stroke-width="3" filter="url(#b2)"/>'''
    return svg_wrap(defs, body)


def wp_clouds(phase, seed=3):
    """Clouds: pill and round clouds drifting diagonally, from a morning sky to
    a deep blue night."""
    rnd = random.Random(seed)
    dark = phase in ("night", "midnight")
    bg, cloud, cloud_hi, op = {
        "day": (("#3E7BD8", "#8BB3E8", "#F0C9D2"), "#CFE3F8", "#FFFFFF", 0.85),
        "evening": (("#2B2A6B", "#A6528F", "#FFB07A"), "#E58BA0", "#FFE3CF", 0.80),
        "night": (("#0E2440", "#163A63", "#1E4C7E"), "#9CC0E6", "#D5E6F8", 0.55),
        "midnight": (("#030814", "#071429", "#0D2444"), "#38557F", "#6E8FBC", 0.50),
    }[phase]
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
    sky = stars(rnd, 160, op=(0.3, 0.9)) if dark else ""
    body = f'<rect width="{W}" height="{H}" fill="url(#bg)"/>\n{sky}\n' + "\n".join(streaks) + "\n" + "\n".join(shapes)
    return svg_wrap(defs, body)


def wp_glass():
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


def wp_arc(phase):
    """Arc: the edge of a huge glowing disc rising from the bottom of the
    screen, crossed by diagonal beams of light. Pale morning blue, sunset,
    deep blue night, then only its rim under the stars. Original drawing in
    the spirit of the LunariaOS 2026 desktops."""
    cx, cy, R = 2350, 3050, 2250          # disc: its top edge crosses the screen at ~800 px
    p = {
        "day": dict(
            base="#EEF5FE", blobs=("#FFFFFF", 0.9, "#CFE4FD", 0.9, "#BFDDFB", 0.5), band=0.0, beam=0.55,
            disc=("#D2E7FD", "#BFDDFB", "#A9D2FA", "#8EC5F8"), glow="#FFFFFF", glow_op=0.35, inner=1, arc=0.9),
        "evening": dict(
            base="#1A1036", blobs=("#4A2BC8", 0.85, "#E8567E", 0.85, "#FF9A5C", 0.5), band=0.55, beam=0.5,
            disc=("#4326B8", "#A63FC4", "#F4687C", "#FFC079"), glow="#FF8F7A", glow_op=0.45, inner=0.9, arc=0.45),
        "night": dict(
            base="#01030A", blobs=("#3340FF", 0.85, "#0C58E8", 0.9, "#0A2C9E", 0.5), band=0.92, beam=0.55,
            disc=("#0A3BD0", "#1E6BFF", "#3FA6FF", "#7DD8FF"), glow="#2E7BFF", glow_op=0.35, inner=1, arc=0.35),
        "midnight": dict(
            base="#01020A", blobs=("#0D1450", 0.8, "#06205C", 0.8, "#061A55", 0.5), band=0.9, beam=0.16,
            disc=("#030A26", "#06163F", "#0A2566", "#12409A"), glow="#2E7BFF", glow_op=0.5, inner=0.3, arc=0.2),
    }[phase]
    c1, o1, c2, o2, c3, o3 = p["blobs"]
    base, band_op, beam_op, disc, rim, glow = p["base"], p["band"], p["beam"], p["disc"], "#FFFFFF", p["glow"]
    inner = "" if p["inner"] == 1 else f' opacity="{p["inner"]}"'
    blobs = [(250, -250, 1500, c1, o1), (3650, 650, 1350, c2, o2), (1900, 2100, 900, c3, o3)]
    defs = f'''<linearGradient id="disc" x1="{cx - R * 0.7}" y1="{cy - R}" x2="{cx + R * 0.5}" y2="{cy - R * 0.1}" gradientUnits="userSpaceOnUse">
<stop offset="0" stop-color="{disc[0]}"/><stop offset="0.35" stop-color="{disc[1]}"/><stop offset="0.7" stop-color="{disc[2]}"/><stop offset="1" stop-color="{disc[3]}"/></linearGradient>
<linearGradient id="beam" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#FFFFFF" stop-opacity="0"/><stop offset="0.45" stop-color="#FFFFFF" stop-opacity="1"/><stop offset="1" stop-color="#FFFFFF" stop-opacity="0"/></linearGradient>
<clipPath id="inDisc"><circle cx="{cx}" cy="{cy}" r="{R}"/></clipPath>'''
    body = [f'<rect width="{W}" height="{H}" fill="{base}"/>']
    for x, y, r, c, op in blobs:
        body.append(f'<circle cx="{x}" cy="{y}" r="{r}" fill="{c}" opacity="{op}" filter="url(#b120)"/>')
    if band_op:
        # dark diagonal band from the top middle to the bottom left
        body.append(f'<path d="M1350 -200 L2450 -200 L900 2400 L-300 2400 Z" fill="#000000" opacity="{band_op}" filter="url(#b120)"/>')
    if phase == "midnight":
        body.append(stars(random.Random(11), 190, 1500))
    # diagonal beams in the sky (top right towards the middle)
    for (x0, w, op) in ((2950, 70, 1.0), (3250, 26, 0.7), (2650, 14, 0.6)):
        body.append(f'<path d="M{x0} -100 L{x0 + w} -100 L{x0 - 1500 + w} 1500 L{x0 - 1500} 1500 Z" fill="url(#beam)" opacity="{beam_op * op}" filter="url(#b8)"/>')
    # the disc, its glow and a bright rim
    body.append(f'<circle cx="{cx}" cy="{cy}" r="{R + 30}" fill="none" stroke="{glow}" stroke-width="90" opacity="{p["glow_op"]}" filter="url(#b60)"/>')
    body.append(f'<circle cx="{cx}" cy="{cy}" r="{R}" fill="url(#disc)"/>')
    body.append(f'<g clip-path="url(#inDisc)"{inner}>'
                f'<path d="M3300 600 L3650 600 L1900 2300 L1450 2300 Z" fill="url(#beam)" opacity="0.45" filter="url(#b60)"/>'
                f'<path d="M2600 700 L2700 700 L1100 2300 L980 2300 Z" fill="#FFFFFF" opacity="0.18" filter="url(#b30)"/>'
                f'<circle cx="{cx}" cy="{cy}" r="{R - 26}" fill="none" stroke="#FFFFFF" stroke-width="10" opacity="0.35" filter="url(#b8)"/></g>')
    body.append(f'<circle cx="{cx}" cy="{cy}" r="{R}" fill="none" stroke="{rim}" stroke-width="5" opacity="0.95" filter="url(#b2)"/>')
    # a thin second arc on the left
    body.append(f'<path d="M -100 1500 C 500 1350, 1100 1500, 1500 1900" fill="none" stroke="#FFFFFF" stroke-opacity="{p["arc"]}" stroke-width="3" filter="url(#b2)"/>')
    return svg_wrap(defs, "\n".join(body))


def ridge(rnd, y, amp, step=640):
    """A smooth hill line from one side of the picture to the other."""
    pts, x, up = [], -step, rnd.random() < 0.5
    while x <= W + 2 * step:
        pts.append((x, y + (amp if up else -amp) * rnd.uniform(0.45, 1)))
        x += step * rnd.uniform(0.8, 1.25)
        up = not up
    d = f"M {pts[0][0]:.0f} {pts[0][1]:.0f}"
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        m = (x1 - x0) * 0.5
        d += f" C {x0 + m:.0f} {y0:.0f}, {x1 - m:.0f} {y1:.0f}, {x1:.0f} {y1:.0f}"
    return d


def wp_dunes(phase, seed=8):
    """Dunes: soft hills in the haze, one behind the other, under a low sun or
    a full moon."""
    rnd = random.Random(seed)
    sky, hills, orb, lit, lit_op = {
        "day": (("#7FB8F5", "#BBDCFB", "#F3F8FE"), ("#CFE4FA", "#7FB2F3", "#2F6FD6"), "#FFFFFF", "#FFFFFF", 0.55),
        "evening": (("#2A2066", "#B5508C", "#FFB27C"), ("#F59A82", "#A83E84", "#2A1552"), "#FFE6C4", "#FFC08C", 0.55),
        "night": (("#04102E", "#0B2F78", "#2F7BE0"), ("#2F78DC", "#123F92", "#040F2C"), "#E6F1FF", "#7DB8FF", 0.45),
        "midnight": (("#01030A", "#050F28", "#0D2656"), ("#10306A", "#081A40", "#01040E"), "#C9DAF5", "#3F74C4", 0.4),
    }[phase]
    # one place for the sun and the moon: they melt into each other at dusk
    orb_x, orb_y, orb_r, n = 2560, 900, 200, 5

    def mix(a, b, t):
        ch = [int(c[i:i + 2], 16) for c in (a, b) for i in (1, 3, 5)]
        return "#" + "".join(f"{round(ch[i] + (ch[i + 3] - ch[i]) * t):02X}" for i in range(3))

    def hill(t):
        t = min(1, max(0, t)) * 2
        return mix(hills[0], hills[1], t) if t < 1 else mix(hills[1], hills[2], t - 1)

    # many stops: the glow fades without a visible edge
    glow = "".join(f'<stop offset="{i / 16:.4f}" stop-color="{lit}" stop-opacity="{0.6 * (1 - i / 16) ** 3:.4f}"/>' for i in range(17))
    defs = [f'<linearGradient id="bg" x1="0" y1="0" x2="0" y2="{H * 0.72:.0f}" gradientUnits="userSpaceOnUse">{stops(sky)}</linearGradient>',
            f'<radialGradient id="halo">{glow}</radialGradient>',
            # a flat line has a flat box, which would cut its blur: use the whole picture
            f'<filter id="soft" filterUnits="userSpaceOnUse" x="-200" y="-200" width="{W + 400}" height="{H + 400}">'
            f'<feGaussianBlur stdDeviation="30"/></filter>',
            # the light falls from the sun or the moon on the crest of each hill
            f'<radialGradient id="lit" gradientUnits="userSpaceOnUse" cx="{orb_x}" cy="{orb_y}" r="2100">'
            f'<stop offset="0" stop-color="{lit}" stop-opacity="{lit_op}"/><stop offset="1" stop-color="{lit}" stop-opacity="0"/></radialGradient>']
    body = [f'<rect width="{W}" height="{H}" fill="url(#bg)"/>']
    if phase in ("night", "midnight"):
        body.append(stars(random.Random(5), 200, 1150))
    body.append(f'<circle cx="{orb_x}" cy="{orb_y}" r="{orb_r * 6}" fill="url(#halo)"/>'
                f'<circle cx="{orb_x}" cy="{orb_y}" r="{orb_r}" fill="{orb}"/>')
    for i in range(n):
        t = i / (n - 1)
        y = 1180 + 800 * t ** 1.1
        d = ridge(rnd, y, 50 + 130 * t, 760 + 560 * t)
        top, low = hill(t), hill(t - 0.2)
        defs.append(f'<linearGradient id="h{i}" x1="0" y1="{y - 130:.0f}" x2="0" y2="{y + 520:.0f}" gradientUnits="userSpaceOnUse">'
                    f'<stop offset="0" stop-color="{top}"/><stop offset="1" stop-color="{low}"/></linearGradient>'
                    f'<clipPath id="c{i}"><path d="{d} L {W + 900} {H + 50} L -900 {H + 50} Z"/></clipPath>')
        body.append(f'<g clip-path="url(#c{i})"><rect width="{W}" height="{H}" fill="url(#h{i})"/>'
                    f'<path d="{d}" fill="none" stroke="url(#lit)" stroke-width="{70 + 60 * t:.0f}" filter="url(#soft)"/>'
                    f'<path d="{d}" fill="none" stroke="url(#lit)" stroke-width="5" filter="url(#b2)"/></g>')
    return svg_wrap("".join(defs), "\n".join(body))


def wp_silk(phase):
    """Silk: wide ribbons of light folding across the screen, drawn as many
    fine curves between two edges."""
    bg, ribbons, op = {
        "day": (("#F6FAFF", "#E3EFFD", "#CFE3FB"),
                (("#FFFFFF", "#9CCBFB", "#4A93F5"), ("#FFFFFF", "#C4D6FD", "#7C9CF8"), ("#FFFFFF", "#A6E0FA", "#4FB6F2")), 0.9),
        "evening": (("#170E33", "#3A1A55", "#6A2A5E"),
                    (("#FFE0B8", "#FF8A6E", "#C2358A"), ("#FFC0A8", "#C24BC0", "#4A2BC8"), ("#FFE6C8", "#FFA05C", "#E04870")), 0.85),
        "night": (("#020617", "#04123A", "#072261"),
                  (("#B8E4FF", "#2F8CFF", "#0A35C8"), ("#A8B8FF", "#4050F0", "#141E90"), ("#B0F4FF", "#1FA8F0", "#0650B0")), 0.85),
        "midnight": (("#01020A", "#020819", "#040F2E"),
                     (("#4F84C8", "#123C90", "#06143F"), ("#5A66B8", "#1C2470", "#080C30"), ("#4A9CC0", "#0C4C80", "#041C38")), 0.75),
    }[phase]

    def mix(cs, t):
        i = min(int(t * (len(cs) - 1)), len(cs) - 2)
        f = t * (len(cs) - 1) - i
        a, b = ([int(c[k:k + 2], 16) for k in (1, 3, 5)] for c in (cs[i], cs[i + 1]))
        return "#" + "".join(f"{round(x + (y - x) * f):02X}" for x, y in zip(a, b))

    # two edges per ribbon: start, two handles, middle, two handles, end
    shapes = (
        (((-200, 500), (700, 250), (1300, 1250), (2100, 1150), (2900, 1050), (3300, 250), (4100, 350)),
         ((-200, 1250), (900, 1500), (1500, 1000), (2150, 1500), (2800, 2000), (3400, 1150), (4100, 1250))),
        (((-200, 1500), (600, 1250), (1300, 2050), (2000, 1650), (2700, 1250), (3300, 1550), (4100, 900)),
         ((-200, 2350), (800, 1800), (1300, 2500), (2050, 2250), (2800, 2000), (3300, 2400), (4100, 1900))),
        (((-200, 1000), (700, 1500), (1200, 1350), (1900, 1750), (2600, 2150), (3300, 1200), (4100, 1650)),
         ((-200, 1150), (650, 1800), (1300, 1500), (1850, 1980), (2500, 2420), (3400, 1500), (4100, 2300))),
    )
    n = 220
    body = [f'<rect width="{W}" height="{H}" fill="url(#bg)"/>']
    if phase == "midnight":
        body.append(stars(random.Random(4), 120, 900))
    for (e0, e1), colors in zip(shapes, ribbons):
        body.append(f'<g fill="none" opacity="{op}">')
        for i in range(n):
            t = i / (n - 1)
            pt = [(a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t + 46 * math.sin(t * 9 + k * 0.9))
                  for k, (a, b) in enumerate(zip(e0, e1))]
            # the curve stays smooth in the middle: both handles on one line
            pt[4] = (2 * pt[3][0] - pt[2][0], 2 * pt[3][1] - pt[2][1])
            q = [f"{x:.0f} {y:.1f}" for x, y in pt]
            shade = 0.5 + 0.5 * math.sin(t * 7.5 - 1.2)          # folds
            fade = min(1, (1 - t) * 2.2) * (0.35 + 0.65 * min(1, t * 12))
            body.append(f'<path d="M {q[0]} C {q[1]}, {q[2]}, {q[3]} C {q[4]}, {q[5]}, {q[6]}" '
                        f'stroke="{mix(colors, 0.08 + 0.92 * (0.55 * t + 0.45 * shade))}" stroke-width="9" stroke-opacity="{0.55 * fade:.3f}"/>')
        q = [f"{x} {y}" for x, y in e0]
        body.append("</g>")
    defs = f'<linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">{stops(bg)}</linearGradient>'
    return svg_wrap(defs, "\n".join(body))


SETS = {"Arc": wp_arc, "Dunes": wp_dunes, "Silk": wp_silk, "Halo": wp_halo, "Clouds": wp_clouds}


def generate():
    # One package per picture: Plasma picks a package's dark variant from the
    # Plasma style, which is always dark here, so they are separate.
    out = {}
    for name, draw in SETS.items():
        for phase in PHASES:
            suffix = "" if phase == "day" else phase.capitalize()
            out[name + suffix] = (f"{name} {suffix}".strip(), draw(phase))
    out["Glass"] = ("Glass", wp_glass())
    for name, (title, svg) in out.items():
        write(f"tools/wallpaper-src/{name}.svg", svg)
        write(f"wallpapers/Lunaria{name}/metadata.json", json.dumps({
            "KPlugin": {"Id": f"Lunaria{name}", "Name": f"Lunaria {title}",
                        "Authors": [{"Name": "Noam"}], "License": "CC-BY-SA-4.0"}},
            indent=2, ensure_ascii=False) + "\n")

    # what the dynamic wallpaper shows (its files sit next to wallpapers/ in
    # ~/.local/share: plasma/wallpapers/org.lunaria.dynamic/contents/ui/)
    write("wallpaper-plugin/org.lunaria.dynamic/contents/ui/sets.js", f'''.pragma library
// Generated by tools/lunaria/wallpapers.py
// the settings translate these names when they show them
var names = [{", ".join(f'QT_TR_NOOP("{n}")' for n in SETS)}];

// the dark version is one step darker, so that it is never pale
var light = {{ day: "", evening: "Evening", night: "Night" }};
var dark = {{ day: "Night", evening: "Evening", night: "Midnight" }};

function picture(set, moment, isDark) {{
    var name = (names.indexOf(set) < 0 ? names[0] : set) + (isDark ? dark : light)[moment];
    // the lock and login screens use this one as a PNG
    var ext = name === "{PNG}" ? "png" : "jpg";
    return "../../../../../wallpapers/Lunaria" + name + "/contents/images/{W}x{H}." + ext;
}}
''')

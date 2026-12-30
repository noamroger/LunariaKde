"""Wallpaper sources (tools/wallpaper-src/) and packages (wallpapers/).
The PNGs are rendered from the sources by tools/render-wallpapers.sh."""
import json
import random

from .common import write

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


def generate():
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

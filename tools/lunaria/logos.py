"""Launcher logos (icons/)."""
from .common import write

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
    # Crescent moon with a four-point star in its opening (default since 1.7,
    # matches the LunariaOS taskbar mark; original drawing)
    "sparkle": logo_head(31.0, 32.0, 56) + '''<defs>
<mask id="c"><rect width="64" height="64" fill="#fff"/><circle cx="44" cy="28" r="16" fill="#000"/></mask>
</defs>
<circle cx="30" cy="32" r="22" fill="#FFFFFF" mask="url(#c)"/>
<path d="M44 21.5 C44.9 28.2 46.3 29.6 53 30.5 C46.3 31.4 44.9 32.8 44 39.5 C43.1 32.8 41.7 31.4 35 30.5 C41.7 29.6 43.1 28.2 44 21.5 Z" fill="#FFFFFF"/>
</svg>
''',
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
DEFAULT_LOGO = "sparkle"


def generate():
    for name, svg in LOGOS.items():
        write(f"icons/logos/{name}.svg", svg)
    write("icons/lunaria-start.svg", LOGOS[DEFAULT_LOGO])

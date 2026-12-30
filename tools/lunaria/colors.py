"""KDE color schemes (color-schemes/)."""
from .common import rgb, write
from .tokens import PALETTES, SHELL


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


def generate():
    for p in PALETTES.values():
        write(f"color-schemes/{p['id']}.colors", scheme_text(p))

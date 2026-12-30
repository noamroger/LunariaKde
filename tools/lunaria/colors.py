"""KDE color schemes (color-schemes/)."""
from .common import rgb, write
from .tokens import PALETTES, SHELL


def scheme_text(p):
    def group(bg, alt, fg=p["fg"], muted=p["fg_muted"], active=p["accent_text"], link=p["accent_text"],
              visited=p["visited_text"], negative=p["negative_text"], neutral=p["neutral_text"],
              positive=p["positive_text"]):
        return (
            f"BackgroundAlternate={rgb(alt)}\nBackgroundNormal={rgb(bg)}\n"
            f"DecorationFocus={rgb(p['accent'])}\nDecorationHover={rgb(p['hover'])}\n"
            f"ForegroundActive={rgb(active)}\nForegroundInactive={rgb(muted)}\n"
            f"ForegroundLink={rgb(link)}\nForegroundNegative={rgb(negative)}\n"
            f"ForegroundNeutral={rgb(neutral)}\nForegroundNormal={rgb(fg)}\n"
            f"ForegroundPositive={rgb(positive)}\nForegroundVisited={rgb(visited)}\n")

    # on the accent, only near-white can be read
    on_accent = dict.fromkeys(("fg", "muted", "active", "link", "visited", "negative", "neutral", "positive"), p["sel_fg"])
    on_shell = {"fg": SHELL["fg"], "muted": SHELL["fg_inactive"], "active": SHELL["link"], "link": SHELL["link"],
                "visited": SHELL["visited"], "negative": SHELL["negative"], "neutral": SHELL["neutral"],
                "positive": SHELL["positive"]}
    return "\n".join([
        "[ColorEffects:Disabled]\nColor=56,56,56\nColorAmount=0\nColorEffect=0\n"
        "ContrastAmount=0.65\nContrastEffect=1\nIntensityAmount=0.1\nIntensityEffect=2\n",
        "[ColorEffects:Inactive]\nChangeSelectionColor=true\nColor=112,111,110\n"
        "ColorAmount=0.025\nColorEffect=2\nContrastAmount=0.1\nContrastEffect=2\n"
        "Enable=false\nIntensityAmount=0\nIntensityEffect=0\n",
        "[Colors:Button]\n" + group(p["button"], p["alt"]),
        "[Colors:Complementary]\n" + group(SHELL["window"], SHELL["alt"], **on_shell),
        "[Colors:Header]\n" + group(p["header"], p["header"]),
        "[Colors:Header][Inactive]\n" + group(p["header"], p["header"]),
        "[Colors:Selection]\n" + group(p["accent_fill"], p["accent_fill"], **on_accent),
        "[Colors:Tooltip]\n" + group(p["tooltip"], p["tooltip"]),
        "[Colors:View]\n" + group(p["view"], p["row"]),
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

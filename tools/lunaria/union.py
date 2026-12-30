"""Style of the Qt and Kirigami apps for Union, KDE's CSS style engine
(Plasma 6.8 and later, still in development): union/lunaria/.

Union has no way to inherit from a style that is installed elsewhere, so the
style holds a copy of Breeze's own CSS (tools/union-src/breeze/, from the
version in BREEZE), changed in three ways:

- VARIABLES gives another value to some of its variables;
- REPLACED lists its files that are replaced by one written here;
- rules() is imported last, so it wins over the rules of Breeze.

One style serves the light and dark versions: every colour is computed from the
colour scheme in use (color-schemes/, made from the same tokens). A token that
is not in the schemes becomes a share of two colours that are.

Union's CSS is smaller than a browser's: no calc(), and only mix(),
modify-color(... set-alpha N) and custom-color() for computed colours. An
unknown variable makes it drop the block, hence verify().
To update Breeze: tools/union-src/README.md.
"""
import json
import re

from .common import read, write
from .kvantum import mix
from .tokens import PALETTES, RADIUS

STYLE = "lunaria"
VERSION = "1.0"          # raise it with any change: "union-styletool update" compares it
BREEZE = "6.8.4"
SOURCE = "tools/union-src/breeze"
REPLACED = ("tabs.css",)
FUNCTIONS = {"mix", "modify-color", "custom-color", "rgb", "rgba", "url"}

BUTTON = 32              # height of buttons and fields (px)
TAB = 34                 # tabs, with 2 px of air around
CHECK = 16               # check boxes and radio buttons. In lists Union always leaves 16 px
SWITCH = (36, 20, 14)    # width, height, knob
KNOB = 20                # sliders


def image(body):
    """A 16 x 16 mask: Union fills it with the colour the CSS gives."""
    return ('<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 16 16" fill="none" '
            f'stroke-linecap="round" stroke-linejoin="round">{body}</svg>\n')


IMAGES = {   # same drawings as the Kvantum style. The first three names are Breeze's
    "checkmark": image('<path d="M4.4 8.3 7 10.9 11.8 5.4" stroke="#000" stroke-width="2"/>'),
    "indeterminate": image('<path d="M4.4 8H11.6" stroke="#000" stroke-width="2"/>'),
    "radio": image('<circle cx="8" cy="8" r="3" fill="#000"/>'),
    "knob": image('<circle cx="8" cy="8" r="4.2" fill="#000"/>'),
}


def shared(token):
    """One value for both versions, from an opacity they nearly share."""
    values = [p[token] for p in PALETTES.values()]
    return round(sum(values) / len(values), 3)


def scheme(colour_set, *role, group="active"):
    args = ", ".join(f'"{a}"' for a in ("kcolorscheme", group, colour_set, *role))
    return f"custom-color({args})"


def alpha(colour, a):
    return f"modify-color({colour} set-alpha {round(a, 3)})"


# written in full, not as variables: a variable must be defined above its use
TEXT = scheme("window", "foreground", "text")
BUTTON_BODY = scheme("button", "background", "normal")
HAIRLINE = alpha(TEXT, shared("hairline_op"))
FIELD = alpha(TEXT, shared("field_border_op"))
TINT = shared("tint_op")
HOVER = shared("hover_op")

VARIABLES = {
    # ---- sizes
    "corner-radius": f"{RADIUS['item']}px",
    "scrollbar-size": "14px",
    # ---- colours. "highlight" is behind white text, "accent" (added) is not.
    # Never use the scheme's frame colour: a hairline of the text colour instead
    "window-border-color": HAIRLINE,
    "view-border-color": HAIRLINE,
    "header-border-color": HAIRLINE,
    "card-hover-color": f"mix(var(--card-background-color), {TEXT}, {HOVER})",
    "card-pressed-color": f"mix(var(--card-background-color), {TEXT}, {round(HOVER * 2, 3)})",
    "highlight-hover-color": alpha(TEXT, HOVER),
    "focus-outline-alpha": "1.0",
    "window-active-border-color": HAIRLINE,
    "window-inactive-border-color": HAIRLINE,
    "header-active-border-color": HAIRLINE,
    "header-inactive-border-color": HAIRLINE,
    # ---- buttons: raised pills
    "button-active-border-color": HAIRLINE,
    "button-inactive-border-color": HAIRLINE,
    "button-active-header-border-color": HAIRLINE,
    "button-active-highlight-color": "mix(var(--button-active-background-color), var(--button-active-text-color), 0.14)",
    "button-active-header-highlight-color": "mix(var(--button-active-background-color), var(--button-active-text-color), 0.14)",
    "button-active-checked-color": f"mix(var(--button-active-background-color), var(--accent-color), {TINT})",
    "button-active-header-checked-color": f"mix(var(--button-active-background-color), var(--accent-color), {TINT})",
    "combobox-popup-highlight-color": f"mix(var(--combobox-popup-background-color), {TEXT}, {round(HOVER * 1.6, 3)})",
    # ---- check boxes: solid once checked
    "checkable-indicator-active-background-color": "var(--view-background-color)",
    "checkable-indicator-active-border-color": alpha(TEXT, 0.42),
    "checkable-indicator-active-highlight-color": "var(--highlight-color)",
    "checkable-indicator-active-highlight-border-color": "var(--highlight-color)",
    "switch-indicator-active-background-color": f"mix(var(--window-background-color), {TEXT}, 0.22)",
    "switch-indicator-active-highlight-color": "var(--highlight-color)",
    "switch-handle-active-background-color": "rgb(255, 255, 255)",
    # ---- sliders, progress bars
    "bar-active-background-color": f"mix(var(--window-background-color), {TEXT}, 0.14)",
    "bar-track-active-background-color": "var(--accent-color)",
    "bar-track-active-border-color": "var(--accent-color)",
    "bar-handle-active-background-color": "rgb(255, 255, 255)",
    "bar-handle-active-highlight-color": "rgb(255, 255, 255)",
    "bar-handle-active-border-color": "rgba(0, 0, 0, 0.14)",
    "bar-handle-size": f"{KNOB}px",
}
ADDED = {
    "accent-color": scheme("window", "decoration", "focus"),
    "button-hover-color": f"mix({BUTTON_BODY}, {TEXT}, 0.08)",
    "tint-color": alpha("var(--accent-color)", TINT),
    "field-border-color": FIELD,
}


def rules():
    r, pill = RADIUS, min(RADIUS["button"], BUTTON // 2)
    sw, sh, knob = SWITCH
    menu_hover = alpha(TEXT, HOVER * 1.6)
    return f"""
/* ---- buttons: raised pills, a soft lower edge instead of a gradient */
button,
toolbutton,
combobox,
roundbutton,
delaybutton,
toolbutton.raised {{
    border-radius: {pill}px;

    &:hovered {{
        border-color: var(--button-active-border-color);
        background-color: var(--button-hover-color);
    }}
    &:pressed {{
        border-color: var(--button-active-border-color);
        background-color: var(--button-active-highlight-color);
    }}
    &:checked {{
        border-color: {alpha("var(--accent-color)", 0.55)};
        background-color: var(--button-active-checked-color);
    }}
    &:visual-focus {{
        border: 2px solid var(--accent-color);
        outline: none;
    }}
}}

toolbutton,
button.flat,
combobox.flat,
roundbutton.flat {{
    &:hovered,
    &:visual-focus,
    &:pressed {{
        border: none;
        background-color: {menu_hover};
    }}
    &:checked {{
        border: none;
        background-color: var(--tint-color);
    }}
    &:visual-focus {{
        outline: 2px solid var(--accent-color);
    }}
}}

/* ---- fields */
combobox {{
    border-radius: {r["field"]}px;
    border: 1px solid var(--field-border-color);
}}

textfield,
searchfield,
spinbox {{
    border-radius: {r["field"]}px;
    border: 1px solid var(--field-border-color);

    &:hovered {{
        border: 1px solid {alpha(TEXT, 0.3)};
    }}
    &:active-focus,
    &:visual-focus {{
        border: 2px solid var(--accent-color);
        outline: none;
    }}
}}

/* ---- check boxes, radio buttons, switches */
checkbox,
checkdelegate,
menuitem,
radiobutton,
radiodelegate {{
    & > indicator {{
        width: {CHECK}px;
        height: {CHECK}px;
        border-radius: 5px;
    }}
    &:checked > indicator,
    &.indeterminate > indicator {{
        background-image-mask-color: var(--highlight-text-color);
    }}
    &.indeterminate > indicator {{
        border-color: var(--highlight-color);
        background-color: var(--highlight-color);
    }}
}}

radiobutton,
radiodelegate,
menuitem.exclusive {{
    & > indicator {{
        border-radius: {CHECK // 2}px;
    }}
}}

switch,
switchdelegate {{
    & > indicator {{
        width: {sw}px;
        height: {sh}px;
        border-radius: {sh // 2}px;
        border: none;

        & > handle {{
            width: {knob}px;
            height: {knob}px;
            margin: {(sh - knob) // 2}px;
            border-radius: {knob // 2}px;
            border: none;
        }}
    }}
}}

/* ---- lists: rounded rows without an outline */
itemdelegate,
checkdelegate,
radiodelegate,
switchdelegate,
swipedelegate,
itemviewitem,
treeviewdelegate,
tableviewdelegate {{
    &:hovered,
    &:active-focus {{
        border: none;
        background-color: var(--highlight-hover-color);
    }}
    &:pressed,
    &:highlighted {{
        border: none;
        background-color: var(--highlight-color);
    }}
}}

/* A selection without the keyboard focus. Apps that draw their own text (KDE's
   settings lists, Places) write it there in the normal colour, and in white
   when the list has the focus: a pale row suits the first, not the second. */
itemviewitem:highlighted {{
    color: {TEXT};
    background-color: var(--tint-color);

    &:active-focus {{
        color: var(--highlight-text-color);
        background-color: var(--highlight-color);
    }}
}}

/* ---- menus and tooltips */
menu,
popup {{
    border-radius: {r["menu"]}px;
    background-color: var(--view-background-color);
}}

menuitem {{
    border-radius: 7px;

    &:hovered,
    &:pressed,
    &.with-submenu:highlighted,
    &.with-submenu:pressed {{
        border: none;
        background-color: {menu_hover};
        color: {TEXT};
    }}
}}

menubaritem {{
    border-radius: 8px;

    &:hovered,
    &:highlighted,
    &:pressed {{
        border: none;
        background-color: {menu_hover};
        color: {TEXT};
    }}
}}

tooltip {{
    border-radius: {r["menu"]}px;
    border: none;
    color: var(--complementary-text-color);
    background-color: mix(var(--complementary-background-color), var(--complementary-text-color), 0.08);
}}

dialog {{
    border-radius: {r["popup"]}px;
}}

/* ---- cards */
card,
groupbox {{
    border-radius: {r["card"]}px;
}}

groupbox {{
    background-color: var(--card-background-color);
}}

/* ---- one surface: no line between the bars and the content */
toolbar {{
    border: none;

    &.header,
    &.footer {{
        border: none;
    }}
}}

statusbar,
applicationheader.with-separator {{
    border: none;
}}

/* ---- sliders, progress bars, scroll bars */
progressbar,
slider,
rangeslider {{
    border: none;
    border-radius: 3px;

    & > track,
    & > chunk,
    & > fill {{
        border: none;
        border-radius: 3px;
    }}
}}

slider > handle,
rangeslider > handle {{
    background-image: url("../images/knob.svg") mask var(--accent-color);
}}

dial > handle {{
    border: none;
    background-color: var(--accent-color);
}}

scrollbar {{
    padding: 4px;

    &.horizontal,
    &.vertical {{
        border: none;
    }}
    & > handle {{
        border: none;
        background-color: {alpha(TEXT, 0.28)};

        &:hovered {{
            background-color: {alpha(TEXT, 0.45)};
        }}
        &:pressed {{
            background-color: {alpha(TEXT, 0.6)};
        }}
    }}
}}
"""


def tabs():
    pill = min(RADIUS["button"], BUTTON // 2)
    return f"""
/* Pills, the current one raised, whatever the side the tabs are on. */
tabbutton {{
    width: 100px;
    height: {TAB}px;
    padding: var(--medium-spacing);
    padding-left: 14px;
    padding-right: 14px;
    inset: 2px;
    border-radius: {pill}px;
    border: 1px solid transparent;
    color: {scheme("window", "foreground", "inactive")};

    text-wrap-mode: no-wrap;
    icon-alignment: content start center 0;
    text-alignment: content center center 0;

    &[direction="left"],
    &[direction="right"] {{
        width: {TAB}px;
        height: 100px;
        padding: var(--medium-spacing);
        padding-top: 14px;
        padding-bottom: 14px;
    }}
    &[display="icon-only"] {{
        icon-alignment: content center center 0;
        width: var(--icon-size-small);
        height: var(--icon-size-small);
    }}
    &:hovered,
    &:pressed {{
        color: {TEXT};
        background-color: var(--highlight-hover-color);
    }}
    &:checked,
    &:highlighted {{ /* highlighted: Qt Widgets */
        color: {TEXT};
        border: 1px solid var(--button-active-border-color);
        background-color: var(--button-active-background-color);
    }}
    &:disabled {{
        color: var(--button-disabled-text-color);
    }}

    & > closebutton {{
        layout-alignment: content end center 0;
        width: var(--icon-size-small);
        height: var(--icon-size-small);
        icon-name: "window-close-symbolic";
        border-radius: 8px;

        &:hovered,
        &:pressed {{
            background-color: {alpha(TEXT, 0.14)};
        }}
        &:disabled {{
            icon-color: var(--button-disabled-text-color);
        }}
    }}
}}

tabbar {{
    height: {TAB}px;
    width: 100px;
    spacing: 2px;
}}

tabwidget {{
    padding: var(--large-spacing);
    border: 1px solid var(--window-border-color);
    border-radius: {RADIUS["box"]}px;
    background-color: var(--card-background-color);
}}
"""


# ------------------------------------------------------------------ writing
def own(css):
    """The variables get the name of the style. Union 6.8.0 to 6.8.4 use
    cxx-rust-cssparser 1.1.0, which keeps one table of variables for all the
    styles an app loads (System Settings loads them all): without this, Lunaria
    could take Breeze's values and Breeze ours."""
    return re.sub(r"--(?=[a-z])", f"--{STYLE}-", css)


def breeze(name, used):
    css = read(f"{SOURCE}/{name}")

    def value(m):
        used.add(m[1])
        return f"--{m[1]}: {VARIABLES[m[1]]};" if m[1] in VARIABLES else m[0]

    css = re.sub(r"--([a-z-]+):\s*([^;]+);", value, css)
    if name == "variables.css":
        added = "".join(f"    --{k}: {v};\n" for k, v in ADDED.items())
        css, n = re.subn(r"^:root \{\n", lambda m: m[0] + added, css, count=1, flags=re.M)
        assert n, "variables.css no longer starts with :root"
    return css


def verify(files):
    """What Union's parser would refuse: it drops a whole block without a word
    in the app. files: the CSS in the order of the imports."""
    known = set()
    for name, css in files:
        css = re.sub(r"/\*.*?\*/", "", css, flags=re.S)
        if css.count("{") != css.count("}"):
            raise SystemExit(f"union: {name}: unbalanced braces")
        # definitions and uses, in the order of the file
        for m in re.finditer(r"(--[a-z-]+)\s*:|var\((--[a-z-]+)\)|([a-z-]+)\(", css):
            if m[2] and m[2] not in known:
                raise SystemExit(f"union: {name}: {m[2]} is used before it is defined")
            if m[3] and m[3] not in FUNCTIONS:
                raise SystemExit(f"union: {name}: {m[3]}() does not exist in Union")
            if m[1]:
                known.add(m[1])


def check_contrast():
    """4.5:1 for the text on the colours that are computed here. The ones of the
    schemes are checked by tools/check-contrast.py."""
    def luminance(c):
        v = [int(c[i:i + 2], 16) / 255 for i in (1, 3, 5)]
        v = [x / 12.92 if x <= 0.03928 else ((x + 0.055) / 1.055) ** 2.4 for x in v]
        return 0.2126 * v[0] + 0.7152 * v[1] + 0.0722 * v[2]

    for p in PALETTES.values():
        for text, back in [(p["fg"], mix(p[b], p["accent"], TINT)) for b in ("window", "view", "button")] + [
                (p["fg"], mix(p["button"], p["fg"], 0.14)), (p["fg"], mix(p["view"], p["fg"], HOVER * 1.6)),
                (p["fg_muted"], p["window"]), (p["sel_fg"], p["accent_fill"])]:
            hi, lo = sorted((luminance(text), luminance(back)), reverse=True)
            if (hi + 0.05) / (lo + 0.05) < 4.5:
                raise SystemExit(f"union: {p['id']}: {text} on {back} cannot be read")


def generate():
    check_contrast()
    base = f"union/{STYLE}"
    note = "/* Generated by tools/lunaria/union.py, do not edit. */\n"
    used = set()
    names = re.findall(r'@import "([a-z]+\.css)"', read(f"{SOURCE}/style.css"))
    files = []
    for name in names:
        css = tabs() if name in REPLACED else breeze(name, used).replace("../images/", "../../images/")
        files.append((name if name in REPLACED else f"breeze/{name}", own(css)))
    files.append(("lunaria.css", own(rules())))
    unknown = set(VARIABLES) - used
    if unknown:
        raise SystemExit(f"union: variables Breeze no longer has: {', '.join(sorted(unknown))}")
    verify(files)
    for name, css in files:
        source = f"/* From Union's Breeze {BREEZE}, see LICENSE.breeze. */\n" if name.startswith("breeze/") else ""
        write(f"{base}/contents/css/{name}", note + source + css)
    write(f"{base}/contents/css/style.css", note + "".join(f'@import "{name}";\n' for name, _ in files))
    for svg, drawing in IMAGES.items():
        write(f"{base}/contents/images/{svg}.svg", drawing)
    write(f"{base}/LICENSE.breeze", read(f"{SOURCE}/LICENSE"))
    write(f"{base}/metadata.json", json.dumps({
        "input-type": "css", "input-version": 1, "name": "Lunaria",
        "description": "Pills, cards and a blue accent, in the colours of the color scheme.",
        "version": VERSION, "license": "BSD-2-Clause",
        "url": "https://github.com/noamroger/LunariaKde",
        "authors": ["Noam", "Arjen Hiemstra (Breeze)", "Akseli Lahtinen (Breeze)"],
    }, indent=4) + "\n")

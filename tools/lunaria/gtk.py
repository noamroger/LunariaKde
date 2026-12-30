"""GTK theme (gtk/): GTK 3, GTK 4 and libadwaita, light and dark.

The styles are in tools/templates/gtk/. They use the colour names that Plasma
writes to ~/.config/gtk-*.0/colors.css: GTK 3 follows the KDE colour scheme and
accent, GTK 4 the accent and the light or dark mode. palette() gives the same
names Lunaria's own values, for the apps that cannot read that file and for
systems without KDE's GTK module.
"""
import re

from .common import read, write
from .tokens import DURATION, PALETTES, RADIUS, SHELL, WINDOW_RIM

THEMES = {"light": "Lunaria", "dark": "Lunaria-Dark"}

# Same drawings as the window buttons of aurorae.py, as fills only: GTK
# recolours the fills of a symbolic icon, not its strokes.
CROSS = "M4.35 2.65 L8 6.3 L11.65 2.65 A1.2 1.2 0 0 1 13.35 4.35 L9.7 8 L13.35 11.65 A1.2 1.2 0 0 1 11.65 13.35 " \
        "L8 9.7 L4.35 13.35 A1.2 1.2 0 0 1 2.65 11.65 L6.3 8 L2.65 4.35 A1.2 1.2 0 0 1 4.35 2.65 Z"
SHEET = "M4.2 5.4 V8.9 A2.9 2.9 0 0 0 7.1 11.8 H10.8 V12 A2.2 2.2 0 0 1 8.6 14.2 H4.2 A2.2 2.2 0 0 1 2 12 V7.6 A2.2 2.2 0 0 1 4.2 5.4 Z"
GLYPHS = {
    "minimize": '<rect x="2" y="6.8" width="12" height="2.4" rx="1.2"/>',
    "maximize": f'<rect x="5.2" y="1.8" width="8.8" height="8.8" rx="2.2"/><path d="{SHEET}" fill-opacity="0.35"/>',
    "close": f'<path d="{CROSS}"/>',
}


def palette(p):
    """KDE's names for the colours of a palette of tokens.py."""
    names = {
        "theme_bg_color": "window", "theme_fg_color": "fg", "theme_base_color": "view",
        "theme_text_color": "fg", "theme_selected_bg_color": "sel_bg", "theme_selected_fg_color": "sel_fg",
        "theme_button_background_normal": "button", "link_color": "link", "link_visited_color": "visited",
        "error_color": "negative", "warning_color": "neutral", "success_color": "positive",
    }
    return "".join(f"@define-color {name}_breeze {p[key].lower()};\n" for name, key in names.items())


def neutrals(p, prefix="l"):
    """The same colours for our own names, for GTK 4 (see libadwaita.css)."""
    return "".join(f"@define-color {prefix}_{name} {p[key].lower()};\n"
                   for name, key in (("window", "window"), ("view", "view"), ("card", "button"), ("fg", "fg")))


def window_buttons(selector, assets):
    """The states of the three window buttons: a glyph over a round highlight."""
    fg, red = "@l_fg", "@error_color_breeze"
    out = []
    for kind in GLYPHS:
        glyph = f'-gtk-recolor(url("{assets}{kind}-symbolic.svg"))'

        def rule(state, circle, color):
            layers = [glyph] + ([f"radial-gradient(circle 14px at center, {circle} 13px, transparent 14px)"] if circle else [])
            sizes = ["16px 16px", "100% 100%"][:len(layers)]
            out.append(f"{selector}.{kind}{state} {{ color: {color}; background-image: {', '.join(layers)}; background-size: {', '.join(sizes)}; }}")

        close = kind == "close"
        rule("", None, fg)
        rule(":backdrop", None, f"alpha({fg}, 0.4)")
        rule(":hover", red if close else f"alpha({fg}, 0.10)", "#FFFFFF" if close else fg)
        rule(":active", f"shade({red}, 0.85)" if close else f"alpha({fg}, 0.18)", "#FFFFFF" if close else fg)
    return "\n".join(out)


def values(p, assets):
    return {
        **{k: RADIUS[k] for k in ("window", "popup", "card", "field", "item")},
        "hover": DURATION["hover"], "assets": assets,
        "rim": WINDOW_RIM, "edge": WINDOW_RIM + 1, "inner": RADIUS["window"] - WINDOW_RIM,
        "pill_margin": 1 if not assets else 6,   # the bar of libadwaita has its own padding
        "buttons3": window_buttons("button.titlebutton", assets),
        "buttons4": window_buttons("windowcontrols > button", assets),
        "shell_bg": SHELL["button"], "shell_fg": SHELL["fg"],
        **{f"neutrals.{mode}": neutrals(colours, "a") for mode, colours in PALETTES.items()},
        **{f"{mode}.{key}": colour for mode, colours in PALETTES.items() for key, colour in colours.items()},
    }


def template(name, p, assets="assets/"):
    text = read(f"tools/templates/gtk/{name}.css")
    for key, value in values(p, assets).items():
        text = text.replace(f"@@{key}@@", str(value))
    assert "@@" not in text, f"unknown value in {name}.css"
    return text


def for_both(css):
    """Rules of ~/.config/gtk-4.0/gtk.css for libadwaita and for the other apps.
    Only libadwaita has the variables: elsewhere the theme's colour is used. The
    plain declaration comes first for GTK before 4.16, which knows no var()."""
    def declaration(m):
        text = m.group(0)
        if not re.search(r"@l_(card|fg)\b", text):
            return text
        both = text.replace("@l_card", "var(--popover-bg-color, @l_card)").replace("@l_fg", "var(--window-fg-color, @l_fg)")
        return re.sub(r"@l_", "@a_", text) + both

    css = re.sub(r"/\*.*?\*/\n*", "", css, flags=re.S)
    return re.sub(r"(?<=[{;])[^{};]+;", declaration, css)


def stronger(css):
    """Gives each selector the weight of an id, so that it wins over GTK's own
    theme (imported first) whatever the state: :backdrop, :disabled..."""
    def rule(m):
        selectors = re.split(r",(?![^(]*\))", m.group(1))
        return ",\n".join(s.strip() + ":not(#_)" for s in selectors) + " {"

    css = re.sub(r"/\*.*?\*/\n*", "", css, flags=re.S)
    return re.sub(r"(?m)^([^@\s{}][^{};]*?)\s*\{", rule, css)


def generate():
    note = "/* Generated by tools/lunaria/gtk.py from tools/templates/gtk/: do not edit. */\n"

    def theme(p, base, parts, extra=""):
        return note + f'@import url("{base}");\n\n' + palette(p) + "\n" + stronger("\n".join(template(n, p) for n in parts)) + extra

    for key, folder in THEMES.items():
        light, dark = ((PALETTES["light"], PALETTES["dark"]) if key == "light" else (PALETTES["dark"],) * 2)
        # gtk-dark.css: the same theme when apps are asked to prefer dark
        for file, p in (("gtk.css", light), ("gtk-dark.css", dark)):
            is_dark = p is PALETTES["dark"]
            write(f"gtk/themes/{folder}/gtk-3.0/{file}", theme(
                p, f"resource:///org/gtk/libgtk/theme/Adwaita/gtk-contained{'-dark' if is_dark else ''}.css",
                ("common", "gtk3")))
            write(f"gtk/themes/{folder}/gtk-4.0/{file}", theme(
                p, f"resource:///org/gtk/libgtk/theme/Default/Default-{'dark' if is_dark else 'light'}.css",
                ("common", "gtk4", "windowcontrols"), "\n" + neutrals(p)))
        write(f"gtk/themes/{folder}/index.theme",
              f"[Desktop Entry]\nType=X-GNOME-Metatheme\nName={folder}\nComment=Lunaria for GTK apps\nEncoding=UTF-8\n\n"
              f"[X-GNOME-Metatheme]\nGtkTheme={folder}\nIconTheme={folder}\n")

    p = PALETTES["light"]
    write("gtk/libadwaita/lunaria.css", note + for_both(template("libadwaita", p, "") + "\n" + template("windowcontrols", p, "")))
    for key in THEMES:
        write(f"gtk/colors-{key}.css", palette(PALETTES[key]))
    folders = [f"gtk/themes/{f}/gtk-{v}/assets" for f in THEMES.values() for v in ("3.0", "4.0")] + ["gtk/libadwaita"]
    for folder in folders:
        for name, shape in GLYPHS.items():
            write(f"{folder}/{name}-symbolic.svg",
                  f'<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 16 16" fill="#2e3436">{shape}</svg>\n')

    # Firefox, optional (install.d/36-firefox.sh). Each file loads the images next to it.
    write("firefox/userChrome.css", note + template("firefox-chrome", p))
    write("firefox/userContent.css", note + template("firefox-content", p))
    for name, shape in GLYPHS.items():
        write(f"firefox/{name}.svg", '<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 16 16" '
                                     f'fill="context-fill">{shape.replace("fill-opacity", "opacity")}</svg>\n')

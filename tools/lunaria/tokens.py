"""Design tokens: the one place for colours, opacities, radii, spacings and
durations. The generators of this folder read it, and qml.py turns it into the
Theme singleton of the widgets, lock screen and login screen.

When you add a token, put it next to the ones of its kind and say what it is for.
"""

# ---------------------------------------------------------------- colours
PALETTES = {
    # LunariaOS light mode (references of 2026-12-05): #F5F8FB windows,
    # white cards, #4781FF accent
    "light": {
        "id": "LunariaLight", "name": "Lunaria",
        "window": "#F5F8FB", "view": "#FFFFFF", "alt": "#EEF2F7",
        "button": "#FFFFFF", "header": "#F5F8FB", "tooltip": "#FFFFFF",
        "complementary": "#0B1622",
        "fg": "#15191F", "fg_inactive": "#6B7480",
        "accent": "#4781FF", "hover": "#6C9BFF",
        "link": "#3F78F2", "visited": "#7B5CF5",
        "negative": "#E5484D", "neutral": "#F5A524", "positive": "#30A46C",
        "sel_bg": "#4781FF", "sel_fg": "#FFFFFF",
        "title_bg": "#F5F8FB", "outline": "#000000", "outline_op": 0.07,
        "glyph": "#111318",
        "pill": "#FFFFFF",
        "btn_hover": "#E8EDF4",
        # text and fills that must reach 4.5:1 (the plain accent and status
        # colours are too light under or as text)
        "accent_fill": "#2F6BEE",      # behind white text
        "accent_text": "#2F66E0", "fg_muted": "#5F6874",
        "negative_text": "#C9343A", "neutral_text": "#A05E00",
        "positive_text": "#1B7A4B", "visited_text": "#6A48EE",
        "field": "#FFFFFF", "card": "#FFFFFF", "row": "#F6F8FB",
        "ink": "#000000",              # borders and hover, at the opacities below
        "hairline_op": 0.10, "field_border_op": 0.16,
        "tint_op": 0.20,               # accent behind a selected or checked item
        "hover_op": 0.05,              # "outline" colour behind a hovered item
        "groove": "#D9E0EA",           # empty part of sliders and progress bars
        # window frame: rim, title, pill of buttons
        "frame_rim": "#FFFFFF", "frame_rim_op": 0.80, "shadow_set": "light",
        "title_fg": "#1C1C1C", "title_fg_inactive": "#5C626B",
        "glyph_unfocused": "#5C626B", "pill_shadow": 0.075,
    },
    # LunariaOS dark mode: near-black neutral windows, #17191D cards
    "dark": {
        "id": "LunariaDark", "name": "Lunaria Dark",
        "window": "#0C0E11", "view": "#17191D", "alt": "#121418",
        "button": "#1D2025", "header": "#0C0E11", "tooltip": "#1D2025",
        "complementary": "#0B1622",
        "fg": "#F2F4F7", "fg_inactive": "#8A9099",
        "accent": "#2F8CFF", "hover": "#5AA3FF",
        "link": "#5AA3FF", "visited": "#A68CFA",
        "negative": "#F2555A", "neutral": "#F5B340", "positive": "#3DD68C",
        "sel_bg": "#2F8CFF", "sel_fg": "#FFFFFF",
        "title_bg": "#0C0E11", "outline": "#000000", "outline_op": 0.5,
        "glyph": "#F2F4F7",
        "pill": "#1D2025",
        "btn_hover": "#2C3037",
        "accent_fill": "#1A68D6",
        "accent_text": "#5AA3FF", "fg_muted": "#969CA5",
        "negative_text": "#F7777B", "neutral_text": "#F5B340",
        "positive_text": "#3DD68C", "visited_text": "#A68CFA",
        "field": "#121418", "card": "#17191D", "row": "#1B1E22",
        "ink": "#FFFFFF",
        "hairline_op": 0.09, "field_border_op": 0.17,
        "tint_op": 0.30,
        "hover_op": 0.07,
        "groove": "#33383F",
        "frame_rim": "#1C1E22", "frame_rim_op": 0.87, "shadow_set": "dark",
        "title_fg": "#FFFFFF", "title_fg_inactive": "#A3A9B2",
        "glyph_unfocused": "#A3A9B2", "pill_shadow": 0,
    },
}

# "Shell": taskbar, launcher, notifications (always dark). Measured on the
# references: the bar reads #2D3944 over a #CBE4FD wallpaper and #000F1B over
# a dark one, i.e. an almost black navy glass at ~80 %.
SHELL = {
    "id": "LunariaShell", "name": "Lunaria Shell",
    "window": "#0E1923", "view": "#14202B", "alt": "#1A2733",
    "button": "#26323E", "header": "#0E1923", "tooltip": "#0E1923",
    "complementary": "#0E1923",
    "fg": "#F2F5F8", "fg_inactive": "#A7B0BC",
    "accent": "#4781FF", "hover": "#6C9BFF",
    "link": "#6FA3FA", "visited": "#A68CFA",
    "negative": "#F2555A", "neutral": "#F5B340", "positive": "#3DD68C",
    "sel_bg": "#4781FF", "sel_fg": "#FFFFFF",
    "title_bg": "#0E1923",
    # same names as in PALETTES: here the plain colours can already be read
    "accent_fill": "#4781FF", "accent_text": "#6FA3FA", "fg_muted": "#A7B0BC",
    "negative_text": "#F2555A", "neutral_text": "#F5B340", "positive_text": "#3DD68C",
    "visited_text": "#A68CFA", "row": "#1A2733",
}

# Colours of code in the text editors (KDE's syntax highlighting). Each one is
# read as text on "view": keep them at 4.5:1 or more.
SYNTAX = {
    "light": {"keyword": "#7C3AED", "string": "#1B7A4B", "number": "#A05E00", "function": "#2F66E0",
              "type": "#0B7285", "special": "#C2255C", "comment": "#5F6874"},
    "dark": {"keyword": "#C4A7FF", "string": "#7EE0A8", "number": "#F5B340", "function": "#7DB4FF",
             "type": "#67D8EF", "special": "#FF8FB3", "comment": "#969CA5"},
}

# The accents offered by Lunaria Settings, besides any colour of your own. The
# first one is the one of PALETTES. settings/look.sh derives the other shades.
ACCENTS = {
    "blue": "#4781FF", "violet": "#8B5CF6", "pink": "#E0529C", "red": "#E5484D",
    "orange": "#E8752B", "green": "#2B9A66", "teal": "#0E9AA7", "graphite": "#6B7480",
}

# ---------------------------------------------------------------- opacity
PANEL_OPACITY = 0.80     # taskbar glass
DIALOG_OPACITY = 0.62    # popups, launcher, notifications: lighter glass
# Window opacity shared by the decoration and the Kvantum app style
# (reduce_window_opacity = 100 - 100 * WINDOW_OPACITY): you can make out what
# is under a window, blurred, without the heavy "glassmorphism" look.
# 2026 screenshots: windows are almost opaque, so only a hint of the desktop
# shows through (the title bar gets no blur from KWin, so it is a bit more
# opaque than the app body to keep text behind it unreadable)
WINDOW_OPACITY = 0.93
WIDGET_OPACITY = 0.70    # widgets on the desktop: more than popups, for small text
# A button on glass: a light veil with a thin rim
BUTTON_FILL = 0.12
BUTTON_RIM = 0.18

# The two other levels of "Transparency" in Lunaria Settings
CLEAR = {"panel": 0.58, "dialog": 0.48, "tooltip": 0.62, "widget": 0.55, "window": 0.82}
# (solid: 1 everywhere)

# ---------------------------------------------------------------- radii (px)
RADIUS = {
    "window": 24,        # window frame, outside of the rim (20 inside)
    "popup": 18,         # popups of the bar (Plasma dialogs)
    "panel": 16,         # the bar itself
    "tooltip": 14,
    "card": 12,          # a card or row inside a popup
    "field": 12,         # text fields
    "item": 10,          # highlight behind a list or grid item
    "button": 18,        # push and tool buttons: a pill up to 36 px high
    "box": 14,           # group boxes and tab pages in the Qt apps
    "menu": 10,          # menus and tooltips of the apps (KWin blurs 10 at most)
    "plasma_control": 9,  # flat Plasma buttons and tabs
    "plasma_button": 7,  # filled Plasma buttons; more breaks their 16 px check boxes
}

# ---------------------------------------------------------------- spacing (px)
SPACING = {
    "popup_rim": 7,      # glass visible around the card of a popup
    "float_gap": 8,      # between the screen's edges and a floating surface
    "window_shadow": 40,  # room for the shadow around a window
}

# ---------------------------------------------------------------- window frame
WINDOW_RIM = 4           # translucent edge around a window (px)
# Layers that add up: (darkness at the edge, width in px, falloff). The narrow
# one is the shadow of the LunariaOS screenshots, the wide one lifts the window
# in use above the others.
WINDOW_SHADOW = {
    "light": {"active": [(0.070, 16, 1), (0.075, 40, 2)], "inactive": [(0.070, 16, 1)]},
    "dark": {"active": [(0.12, 16, 1), (0.20, 40, 2)], "inactive": [(0.12, 16, 1)]},
}

# ---------------------------------------------------------------- motion (ms)
# One curve for everything, Easing.OutCubic: fast at once, soft at the end, and no
# bounce (LunariaOS has none). These are the times at KDE's normal animation
# speed: Theme (qml.py) and KWin (motion.py) multiply them by the speed chosen in
# System Settings, so never multiply them yourself.
DURATION = {
    "press": 120,        # a control answers the pointer; a menu goes away
    "hover": 150,        # colour changes on hover; a menu appears
    "resize": 260,       # an element grows, shrinks or moves
    "reveal": 360,       # a window, popup or card appears
    "leave": 200,        # a window, popup or card goes away
    "scene": 900,        # a whole picture changes: sky, wallpaper, chart
    "loop": 1600,        # one way of a movement that repeats
}
# What "reduced motion" (set-motion.sh) turns off: things that travel or grow.
# The others are colour changes and fades, which stay.
MOVES = ("resize", "reveal", "loop")

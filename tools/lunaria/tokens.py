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

# ---------------------------------------------------------------- radii (px)
RADIUS = {
    "window": 24,        # window frame, outside of the rim (20 inside)
    "popup": 18,         # popups of the bar (Plasma dialogs)
    "panel": 16,         # the bar itself
    "tooltip": 14,
    "card": 12,          # a card or row inside a popup
    "field": 12,         # text fields
    "item": 10,          # highlight behind a list or grid item
}

# ---------------------------------------------------------------- spacing (px)
SPACING = {
    "popup_rim": 7,      # glass visible around the card of a popup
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
DURATION = {
    "press": 120,        # a control answers the pointer
    "hover": 150,        # colour changes on hover
    "resize": 260,       # an element grows, shrinks or moves
    "reveal": 360,       # a popup or card appears
}

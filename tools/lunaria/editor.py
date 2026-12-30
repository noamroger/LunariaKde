"""Colour themes of the text editors: Kate, KWrite and every app that uses
KDE's editor (apps/editor-themes/).

An editor left on "automatic" takes the theme whose background and selection
match the color scheme, so no setting is needed: BackgroundColor must stay
equal to "view" and TextSelection to "accent_fill" (see colors.py).
"""
import json

from .common import write
from .tokens import PALETTES, SYNTAX


def mix(a, b, amount):
    """Colour a with this amount (0 to 1) of colour b over it."""
    pair = [[int(c[i:i + 2], 16) for i in (1, 3, 5)] for c in (a, b)]
    return "#" + "".join(f"{round(x + (y - x) * amount):02X}" for x, y in zip(*pair))


def theme(variant):
    p, s = PALETTES[variant], SYNTAX[variant]
    view = p["view"]

    def style(color, **more):
        return {"text-color": color, "selected-text-color": p["sel_fg"], **more}

    def tint(color):
        return mix(view, color, 0.14)

    styles = {
        "Normal": style(p["fg"]), "Keyword": style(s["keyword"]), "Function": style(s["function"]),
        "Variable": style(p["fg"]), "ControlFlow": style(s["keyword"], bold=True), "Operator": style(p["fg_muted"]),
        "BuiltIn": style(s["type"]), "Extension": style(s["function"], bold=True),
        "Preprocessor": style(s["special"]), "Attribute": style(s["type"]), "Char": style(s["string"]),
        "SpecialChar": style(s["special"]), "String": style(s["string"]), "VerbatimString": style(s["string"]),
        "SpecialString": style(s["special"]), "Import": style(s["keyword"]), "DataType": style(s["type"]),
        "DecVal": style(s["number"]), "BaseN": style(s["number"]), "Float": style(s["number"]),
        "Constant": style(s["number"]), "Comment": style(s["comment"], italic=True),
        "Documentation": style(s["comment"], italic=True), "Annotation": style(s["special"]),
        "CommentVar": style(s["type"], italic=True),
        "RegionMarker": style(p["fg"], **{"background-color": tint(p["accent"])}),
        "Information": style(p["accent_text"]), "Warning": style(p["neutral_text"]),
        "Alert": style(p["fg"], bold=True, **{"background-color": tint(p["neutral"])}),
        "Error": style(p["negative_text"], underline=True), "Others": style(s["string"]),
    }
    # TODO, FIXME...: KDE's own colours are made for a dark background
    alerts = {f"Alert Level {n}": style(p[f"{c}_text"], bold=True, **{"background-color": mix(view, p[c], 0.07)})
              for n, c in enumerate(("negative", "neutral", "positive"), 1)}
    editor = {
        "BackgroundColor": view, "CodeFolding": tint(p["accent"]), "BracketMatching": mix(view, p["accent"], 0.28),
        "CurrentLine": p["row"], "IconBorder": view, "IndentationLine": p["groove"],
        "LineNumbers": p["fg_muted"], "CurrentLineNumber": p["fg"], "MarkBookmark": p["accent"],
        "MarkBreakpointActive": p["negative"], "MarkBreakpointReached": p["neutral"],
        "MarkBreakpointDisabled": p["visited"], "MarkExecution": p["groove"], "MarkWarning": p["neutral"],
        "MarkError": p["negative"], "ModifiedLines": p["neutral"], "ReplaceHighlight": mix(view, p["positive"], 0.35),
        "SavedLines": p["positive"], "SearchHighlight": mix(view, p["neutral"], 0.40),
        "TextSelection": p["accent_fill"], "Separator": view, "SpellChecking": p["negative"],
        "TabMarker": p["groove"], "TemplateBackground": p["alt"],
        "TemplatePlaceholder": tint(p["accent"]), "TemplateFocusedPlaceholder": mix(view, p["accent"], 0.28),
        "TemplateReadOnlyPlaceholder": tint(p["negative"]), "WordWrapMarker": p["groove"],
    }
    return {
        "metadata": {"name": p["name"] if variant == "dark" else f"{p['name']} Light", "revision": 1,
                     "license": "SPDX-License-Identifier: MIT", "copyright": ["Lunaria"]},
        "text-styles": styles, "editor-colors": editor, "custom-styles": {"Alerts": alerts},
    }


def generate():
    for variant in PALETTES:
        write(f"apps/editor-themes/lunaria-{variant}.theme", json.dumps(theme(variant), indent=2) + "\n")

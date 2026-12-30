"""Durations of the KWin effects and of the installer (tokens.py, DURATION).

KWin effects and shell scripts cannot read the Theme of the widgets: this
writes the values between the two "motion tokens" lines of each file. The rest
of these files is written by hand."""
import glob
import json
import os
import re

from .common import ROOT, read, write
from .tokens import DURATION

BLOCK = re.compile(r"(?<=\n)(//|#) >>> motion tokens.*?\n\1 <<<\n", re.S)
START = " >>> motion tokens, written by tools/lunaria/motion.py: do not edit\n"


def fill(path, mark, lines):
    text = read(path)
    block = mark + START + "".join(line + "\n" for line in lines) + mark + " <<<\n"
    text, found = BLOCK.subn(lambda _: block, text)
    if found != 1:
        raise SystemExit(f"{path}: {found} blocks of motion tokens instead of 1")
    write(path, text)


def generate():
    js = json.dumps(DURATION).replace('"', "").replace("{", "{ ").replace("}", " }")
    for path in sorted(glob.glob(os.path.join(ROOT, "kwin-effects", "*", "contents", "code", "main.js"))):
        fill(os.path.relpath(path, ROOT), "//", [f"const DURATION = {js};"])
    fill("install.d/42-effects.sh", "#",
         [f"EFFECTS_POPUP_IN={DURATION['reveal']}", f"EFFECTS_POPUP_OUT={DURATION['leave']}"])

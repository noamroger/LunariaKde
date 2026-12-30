#!/usr/bin/env python3
"""changelog.py X.Y.Z ["One sentence about the release."]

Joins changes/*.md into a new "## X.Y.Z" section at the top of CHANGELOG.md and
deletes them. For the release branch only; then set VERSION and commit.
changelog.py --check only checks the files (CI)."""
import glob
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
HEADINGS = ["Added", "Changed", "Fixed", "Removed", "For developers"]


def collect(paths):
    sections = {h: [] for h in HEADINGS}
    for path in paths:
        name = os.path.relpath(path, ROOT)
        with open(path, encoding="utf-8") as f:
            before, *parts = re.split(r"^### +(.*?) *\n", f.read(), flags=re.M)
        if before.strip() or not parts:
            sys.exit(f"{name}: every line must be under a '### ' heading")
        for heading, body in zip(parts[::2], parts[1::2]):
            if heading not in sections:
                sys.exit(f"{name}: unknown heading '{heading}' (use: {', '.join(HEADINGS)})")
            if body.strip():
                sections[heading].append(body.strip("\n"))
    return sections


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    paths = [p for p in sorted(glob.glob(f"{ROOT}/changes/*.md")) if os.path.basename(p) != "README.md"]
    sections = collect(paths)
    if sys.argv[1] == "--check":
        print(f"ok: {len(paths)} release note files")
        return
    version, intro = sys.argv[1], sys.argv[2:]
    if not re.fullmatch(r"\d+\.\d+\.\d+", version):
        sys.exit(f"Not a version number: {version}")
    if not paths:
        sys.exit("changes/ has no release notes")
    text = [f"## {version}", ""] + ([intro[0], ""] if intro else [])
    for heading, bodies in sections.items():
        if bodies:
            text += [f"### {heading}", "\n".join(bodies), ""]
    path = f"{ROOT}/CHANGELOG.md"
    with open(path, encoding="utf-8") as f:
        old = f.read()
    if f"\n## {version}\n" in old:
        sys.exit(f"CHANGELOG.md already has a section for {version}")
    at = old.index("\n## ") + 1
    with open(path, "w", encoding="utf-8") as f:
        f.write(old[:at] + "\n".join(text) + "\n" + old[at:])
    for p in paths:
        os.remove(p)
    print(f"CHANGELOG.md: {version} from {len(paths)} files")


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Writes the generated files of the theme from the design tokens
(tools/lunaria/tokens.py).

    python3 tools/generate.py                 everything
    python3 tools/generate.py aurorae qml     only these generators

A generator is a module of tools/lunaria/ with a generate() function: adding
the file is enough. tools/icons.py, tools/splash.py and tools/translations.py
run as well ("icons", "splash", "translations"). Commit the result: CI checks that it is up to date.

Pictures are rendered apart: tools/render-wallpapers.sh, tools/render-splash.sh.
"""
import importlib
import os
import pkgutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
SCRIPTS = ("icons", "splash", "translations")     # the last one completes files of the others


def main(wanted):
    import lunaria
    generators = {}
    for info in pkgutil.iter_modules(lunaria.__path__):
        module = importlib.import_module(f"lunaria.{info.name}")
        if hasattr(module, "generate"):
            generators[info.name] = module.generate
    for name in SCRIPTS:
        generators[name] = lambda n=name: subprocess.run([sys.executable, os.path.join(HERE, n + ".py")], check=True)
    unknown = set(wanted) - set(generators)
    if unknown:
        sys.exit(f"Unknown generator: {', '.join(sorted(unknown))} (choose from: {', '.join(sorted(generators))})")
    chosen = [n for n in generators if not wanted or n in wanted or n == "translations"]
    for name in chosen:
        generators[name]()
    print("generated:", ", ".join(chosen))


if __name__ == "__main__":
    main(sys.argv[1:])

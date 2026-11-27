#!/bin/bash
""":"
exec python3 "$0" "$@"
":"""
# Omarchy runs hooks with bash. The exec above is how this file survives that.
"""Regenerate the local Zed theme after an Omarchy theme switch."""
import json
import sys
import tomllib
from pathlib import Path

COLORS = Path.home() / ".local/state/omarchy/current/theme/colors.toml"
OUTPUT = Path(__file__).resolve().parent / "themes/omarchy.json"


def pick(c, *keys, fallback):
    for key in keys:
        if c.get(key):
            return c[key]
    return fallback


def make_theme(c):
    bg, fg = c["background"], c["foreground"]
    accent, muted = pick(c, "accent", fallback=fg), pick(c, "muted", fallback=fg)
    surface = c.get("lighter_background", bg)
    dark = c.get("dark_background", bg)
    orange = pick(c, "orange", "yellow", fallback=accent)
    style = {
        "background": bg,
        "surface.background": surface,
        "elevated_surface.background": surface,
        "border": surface,
        "border.focused": accent,
        "text": fg,
        "text.muted": muted,
        "text.accent": accent,
        "icon": fg,
        "icon.muted": muted,
        "icon.accent": accent,
        "title_bar.background": dark,
        "toolbar.background": bg,
        "tab_bar.background": dark,
        "tab.active_background": bg,
        "tab.inactive_background": dark,
        "status_bar.background": dark,
        "panel.background": bg,
        "editor.background": bg,
        "editor.foreground": fg,
        "editor.gutter.background": bg,
        "editor.line_number": muted,
        "editor.active_line_number": accent,
        "players": [{"cursor": accent, "selection": pick(c, "selection", fallback=accent), "background": accent}],
        "terminal.background": bg,
        "terminal.foreground": fg,
        "terminal.ansi.black": dark,
        "terminal.ansi.white": fg,
        "terminal.ansi.red": pick(c, "red", fallback=accent),
        "terminal.ansi.green": pick(c, "green", fallback=accent),
        "terminal.ansi.yellow": pick(c, "yellow", fallback=accent),
        "terminal.ansi.blue": pick(c, "blue", fallback=accent),
        "terminal.ansi.magenta": pick(c, "magenta", fallback=accent),
        "terminal.ansi.cyan": pick(c, "cyan", fallback=accent),
        "syntax": {name: {"color": color} for name, color in {
            "comment": muted, "keyword": pick(c, "magenta", fallback=accent),
            "string": pick(c, "green", fallback=accent), "number": orange,
            "constant": orange, "function": pick(c, "blue", fallback=accent),
            "type": pick(c, "yellow", fallback=accent), "tag": pick(c, "red", fallback=accent),
            "attribute": pick(c, "cyan", fallback=accent),
        }.items()},
    }
    return {"$schema": "https://zed.dev/schema/themes/v0.2.0.json",
            "name": "Omarchy", "author": "Local",
            "themes": [{"name": "Omarchy Sync", "appearance": c.get("mode", "dark"), "style": style}]}


if __name__ == "__main__":
    try:
        with COLORS.open("rb") as file:
            theme = make_theme(tomllib.load(file))
    except (OSError, tomllib.TOMLDecodeError, KeyError):
        sys.exit(0)
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT.write_text(json.dumps(theme, indent=2) + "\n")

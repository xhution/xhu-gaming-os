#!/usr/bin/env python3
"""xhu gaming OS: färgar om alla terminalhälsningens teman (blå, lila …) till xhu-grönt."""
import glob
import json
import sys

LIME = "#BFFF00"
folder = sys.argv[1] if len(sys.argv) > 1 else "/usr/share/ublue-os/motd/themes"

for path in glob.glob(f"{folder}/*.json"):
    with open(path) as fh:
        theme = json.load(fh)
    accent = str(theme.get("heading", {}).get("color", ""))

    def walk(node):
        if isinstance(node, dict):
            for key, value in node.items():
                if key == "color" and accent and str(value) == accent:
                    node[key] = LIME
                else:
                    walk(value)
        elif isinstance(node, list):
            for item in node:
                walk(item)

    walk(theme)
    for key in ("link", "link_text", "h1"):
        if isinstance(theme.get(key), dict):
            theme[key]["color"] = LIME
    with open(path, "w") as fh:
        json.dump(theme, fh, indent=2)
print("motd-teman omfärgade till xhu-grönt")

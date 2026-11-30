#!/usr/bin/env python3
"""Save the active Rex window's pane layout to layouts.json.

Run by the save_layout action in init.lua, inside a floating pane, with the
session ID as the only argument. Reads the active window's tiled layout,
converts it to the layouts.json format (every pane becomes "pane"), draws an
ASCII diagram for the new-session picker, and appends or replaces the entry.
"""

import json
import os
import subprocess
import sys

LAYOUTS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "layouts.json")
WIDTH, HEIGHT = 23, 7  # diagram size, matching the built-in entries


def pause(msg):
    print(f"\n  {msg}")
    input("  Press Enter to close ")


def convert(node):
    """Rex inspect layout -> layouts.json layout tree."""
    if "block_id" in node:
        return "pane"
    s = node["split"]
    return {
        "split": {
            "direction": s["direction"],
            "ratio": round(s.get("ratio", 0.5), 2),
            "before": convert(s["before"]),
            "after": convert(s["after"]),
        }
    }


def leaf_rects(node):
    if "block_id" in node:
        yield node["rect"]
    else:
        yield from leaf_rects(node["split"]["before"])
        yield from leaf_rects(node["split"]["after"])


def diagram(node):
    grid = [[" "] * WIDTH for _ in range(HEIGHT)]
    for x, y, w, h in leaf_rects(node):
        x0, x1 = round(x * (WIDTH - 1)), round((x + w) * (WIDTH - 1))
        y0, y1 = round(y * (HEIGHT - 1)), round((y + h) * (HEIGHT - 1))
        for cx in range(x0, x1 + 1):
            for cy in (y0, y1):
                if grid[cy][cx] != "+":
                    grid[cy][cx] = "-"
        for cy in range(y0, y1 + 1):
            for cx in (x0, x1):
                if grid[cy][cx] != "+":
                    grid[cy][cx] = "|"
        for cx, cy in ((x0, y0), (x1, y0), (x0, y1), (x1, y1)):
            grid[cy][cx] = "+"
    return ["".join(row) for row in grid]


def main():
    if len(sys.argv) != 2:
        pause("usage: save-layout.py SESSION_ID")
        return 1
    try:
        out = subprocess.run(
            ["rex", "session", "inspect", sys.argv[1], "--json"],
            check=True,
            capture_output=True,
            text=True,
        ).stdout
    except (OSError, subprocess.CalledProcessError) as e:
        pause(f"rex session inspect failed: {getattr(e, 'stderr', e)}")
        return 1

    session = json.loads(out)
    window = next(
        (
            w
            for w in session["windows"]
            if w["window_id"] == session.get("active_window_id")
        ),
        None,
    )
    tiled = next(
        (l for l in (window or {}).get("layers") or [] if l.get("kind") == "tiled"),
        None,
    )
    if not tiled or not tiled.get("layout"):
        pause("Could not find the active window's layout.")
        return 1

    layout = tiled["layout"]
    art = diagram(layout)
    panes = sum(1 for _ in leaf_rects(layout))

    print("\n  Save current layout\n")
    for line in art:
        print("  " + line)
    print(f"\n  {panes} pane(s)\n")

    name = input("  Name (empty = cancel): ").strip()
    if not name:
        return 0

    with open(LAYOUTS) as f:
        layouts = json.load(f)

    entry = {"name": name, "diagram": art, "layout": convert(layout)}
    existing = next((i for i, l in enumerate(layouts) if l["name"] == name), None)
    if existing is not None:
        if input(f'  "{name}" exists. Replace it? [y/N] ').strip().lower() != "y":
            return 0
        layouts.pop(existing)

    if (
        input("  Make it the default (first in the list)? [y/N] ").strip().lower()
        == "y"
    ):
        layouts.insert(0, entry)
    else:
        layouts.insert(existing if existing is not None else len(layouts), entry)

    tmp = LAYOUTS + ".tmp"
    with open(tmp, "w") as f:
        json.dump(layouts, f, indent=2)
        f.write("\n")
    os.replace(tmp, LAYOUTS)

    pause(f'Saved "{name}" to layouts.json.')
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (KeyboardInterrupt, EOFError):
        sys.exit(0)

#!/usr/bin/env python3
"""Bring the vendored design mockups in line with what the platform can draw.

Two passes, both over inline styles only:

- geometry — radii, padding, margins, gaps and box dimensions — is snapped to the 4 pt grid;
- negative letter spacing is dropped, because tracking on iOS only ever widens.

Everything else — fonts, line heights, opacity, shadows, borders and the drawn phone body —
is left exactly as it was.
"""

import argparse
import collections
import pathlib
import re
import sys

STEP = 4

# Geometry properties, and nothing else.
PROPERTIES = {
    "border-radius",
    "padding", "padding-top", "padding-right", "padding-bottom", "padding-left",
    "margin", "margin-top", "margin-right", "margin-bottom", "margin-left",
    "gap", "row-gap", "column-gap",
    "width", "height",
    "min-width", "min-height", "max-width", "max-height",
}

# The mockups draw an iPhone around every screen. Its parts are not product UI and must keep
# their own measurements, so a style that carries one of these signatures is skipped whole.
CHROME_SIGNATURES = (
    "width:393px;height:852px",          # the device frame
    "position:absolute;top:11px",        # the notch
    "height:54px;padding:0 32px 0 36px",  # the status bar
    "align-items:flex-end;gap:2px",      # the signal bars' row
    "width:3px;height:",                 # one signal bar
    "width:20px;height:11px",            # the battery
    "width:139px;height:5px",            # the home indicator
    "width:125px;height:36px",           # the notch cutout
)

# Below the grid step a value is a stroke or a decoration, not a distance.
FLOOR = STEP

# The screen itself. Not a layout value: it is the device the mockups draw.
PROTECTED = {393.0, 852.0}


def snap(value: float) -> int:
    """Nearest multiple of the step, ties to the even multiple.

    Rounding ties away from zero would pull the design's own ranges apart — a card's 14–18
    padding would land on 16 and 20 rather than both on 16. Ties to even keeps a range
    together and pulls the stray values toward the round steps: 6 and 10 both become 8, 14
    and 18 both become 16.
    """
    quotient = value / STEP
    lower = int(quotient)
    remainder = quotient - lower
    if remainder > 0.5:
        lower += 1
    elif remainder == 0.5 and lower % 2 == 1:
        lower += 1
    return lower * STEP


def snap_declaration(name: str, value: str, tally: collections.Counter) -> str:
    def replace(match: re.Match) -> str:
        number = float(match.group(1))
        if number < FLOOR or number in PROTECTED:
            return match.group(0)
        snapped = snap(number)
        if snapped == number:
            return match.group(0)
        tally[f"{name}: {match.group(1)}px -> {snapped}px"] += 1
        return f"{snapped}px"

    return re.sub(r"(\d+(?:\.\d+)?)px", replace, value)


def snap_style(style: str, tally: collections.Counter) -> str:
    if any(signature in style for signature in CHROME_SIGNATURES):
        return style

    out = []
    for declaration in style.split(";"):
        if ":" not in declaration:
            out.append(declaration)
            continue
        name, _, value = declaration.partition(":")
        if name.strip() in PROPERTIES:
            value = snap_declaration(name.strip(), value, tally)
        out.append(f"{name}:{value}")
    return ";".join(out)


# Tracking only ever widens: see the design document. Negative letter spacing was authored
# against a browser, which renders the system typeface without the optical adjustment iOS makes
# for it, so re-applying it on iOS tightens text the platform has already tightened.
NEGATIVE_TRACKING = re.compile(r";?letter-spacing:-[0-9.]+px")


def drop_negative_tracking(style: str, tally: collections.Counter) -> str:
    def replace(match: re.Match) -> str:
        tally[f"letter-spacing: {match.group(0).lstrip(';')} -> снято"] += 1
        return ""

    return NEGATIVE_TRACKING.sub(replace, style)


def process(path: pathlib.Path, write: bool) -> collections.Counter:
    tally: collections.Counter = collections.Counter()
    lines = path.read_text().split("\n")

    for index, line in enumerate(lines):
        # The icon sprite is one enormous line of path data with no layout in it.
        if 'svg width="0"' in line:
            continue
        lines[index] = re.sub(
            r'style="([^"]*)"',
            lambda m: 'style="' + drop_negative_tracking(snap_style(m.group(1), tally), tally) + '"',
            line,
        )

    if write:
        path.write_text("\n".join(lines))
    return tally


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("files", nargs="+", type=pathlib.Path)
    parser.add_argument("--write", action="store_true")
    args = parser.parse_args()

    grand = 0
    for path in args.files:
        tally = process(path, args.write)
        total = sum(tally.values())
        grand += total
        print(f"\n=== {path.name}: {total} значений")
        for change, count in sorted(tally.items(), key=lambda item: -item[1]):
            print(f"   x{count:<4} {change}")
    print(f"\nвсего: {grand}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

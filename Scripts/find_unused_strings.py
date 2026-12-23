#!/usr/bin/env python3
"""Report string-catalog keys that nothing in the sources refers to.

Xcode cannot do this for us. Its own stale marking works by extracting literals from the code, and
this project reaches its strings through the symbols generated *from* the catalogue
(`String(localized: .aboutScreenTileRate)`), so there is no literal to extract. The trade bought a
compile error for a missing key; this script buys back the other half.

Usage:
    python3 Scripts/find_unused_strings.py            # exits 1 if anything is unused
    python3 Scripts/find_unused_strings.py --list     # print every key with its symbol
"""

import json
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent

CATALOGUES = [
    pathlib.Path("Wake On Lan/Resources/Strings/Localizable.xcstrings"),
    pathlib.Path("IntentSharedSources/Intents.xcstrings"),
]

# Catalogues the system reads straight from the bundle: no code refers to them, by design.
SKIPPED = {"InfoPlist.xcstrings"}


def symbol(key: str) -> str:
    """The identifier Xcode generates for a key.

    Segments split on anything that is not a letter or a digit, each segment's first letter is
    upper-cased and the rest is left alone — `InvalidMACAddress` keeps its run of capitals — then
    the first letter of the whole is lower-cased.
    """
    parts = [p for p in re.split(r"[^A-Za-z0-9]+", key) if p]
    joined = "".join(p[0].upper() + p[1:] for p in parts)
    return joined[0].lower() + joined[1:] if joined else ""


def read(pattern: str) -> str:
    """Every tracked file matching the pattern, concatenated.

    Tracked, so DerivedData cannot answer for itself: the generated symbol file spells out every
    key in the catalogue and would call all of them used.
    """
    listed = subprocess.run(
        ["git", "ls-files", "-z", pattern],
        cwd=ROOT, capture_output=True, text=True, check=True,
    ).stdout.split("\0")
    return "\n".join((ROOT / name).read_text(encoding="utf-8") for name in listed if name)


def main() -> int:
    listing = "--list" in sys.argv
    swift = read("*.swift")
    # `Intents.xcstrings` is keyed by the opaque IDs the intent editor writes (`rD7LLc`), which
    # appear bare in that XML and in no Swift at all.
    intents = read("*.intentdefinition")
    unused: list[tuple[str, str, str]] = []

    for relative in CATALOGUES:
        path = ROOT / relative
        if path.name in SKIPPED or not path.exists():
            continue
        keys = json.loads(path.read_text(encoding="utf-8"))["strings"]
        for key in sorted(keys):
            name = symbol(key)
            # The generated symbol, the raw key as a literal for code that spells it out, or — for
            # the intent strings — the id sitting bare in the definition.
            used = f".{name}" in swift or f'"{key}"' in swift or f">{key}<" in intents
            if listing:
                print(f"{'used  ' if used else 'UNUSED'}  {key}  ->  .{name}")
            elif not used:
                unused.append((relative.name, key, name))

    if listing:
        return 0

    if unused:
        print(f"{len(unused)} string key(s) nothing refers to:\n")
        for catalogue, key, name in unused:
            print(f"  {catalogue}: {key}  (.{name})")
        print("\nDelete them, or point the code at them.")
        return 1

    print("Every string key is referenced.")
    return 0


if __name__ == "__main__":
    sys.exit(main())

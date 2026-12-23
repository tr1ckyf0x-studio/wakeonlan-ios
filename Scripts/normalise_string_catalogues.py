#!/usr/bin/env python3
"""Write every string catalogue the way Xcode writes it.

Xcode owns these files. When a build has something to sync — a new key extracted from a
`Text("literal")`, a changed intent definition — it rewrites the whole catalogue in its own style:
two-space indent, `" : "` between key and value, every object's keys in case-insensitive
alphabetical order, non-ASCII written literally, and no trailing newline. Anything else that writes
the file, `json.dump` included, produces the other style, and the next Xcode build then reformats
all of it. The real change is then one line inside a nine-hundred-line diff.

So the catalogues are kept in Xcode's form at all times, and this script is what puts them there
without needing a build. Its rules were derived from a build that rewrote
`Localizable.xcstrings` on 2026-12-22 and reproduce that output byte for byte; they also reproduce
`InfoPlist.xcstrings`, which Xcode had written earlier, byte for byte.

Usage:
    python3 Scripts/normalise_string_catalogues.py           # rewrite in place
    python3 Scripts/normalise_string_catalogues.py --check   # exit 1 if any file is not normalised
"""

import json
import pathlib
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent


def ordered(value):
    """Every object's keys, case-insensitively alphabetical, all the way down."""
    if isinstance(value, dict):
        return {key: ordered(value[key]) for key in sorted(value, key=str.lower)}
    if isinstance(value, list):
        return [ordered(item) for item in value]
    return value


def render(data) -> str:
    """The catalogue as Xcode would write it. No trailing newline, which is Xcode's own choice."""
    return json.dumps(ordered(data), indent=2, ensure_ascii=False, separators=(",", " : "))


def catalogues() -> list[pathlib.Path]:
    listed = subprocess.run(
        ["git", "ls-files", "-z", "*.xcstrings"],
        cwd=ROOT, capture_output=True, text=True, check=True,
    ).stdout.split("\0")
    return [ROOT / name for name in listed if name]


def main() -> int:
    checking = "--check" in sys.argv
    offenders = []

    for path in catalogues():
        current = path.read_text(encoding="utf-8")
        wanted = render(json.loads(current))
        relative = path.relative_to(ROOT)

        if current == wanted:
            print(f"ok       {relative}")
            continue

        offenders.append(relative)
        if checking:
            print(f"NOT OK   {relative}")
        else:
            path.write_text(wanted, encoding="utf-8")
            print(f"rewrote  {relative}")

    if checking and offenders:
        print(
            "\nRun `make normalise_strings`. Keeping Xcode's own formatting is what stops the next\n"
            "build from reformatting the whole file around one real change."
        )
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""Render a screen, or one element of it, from a vendored design mockup to PNG.

The mockups in `docs/design/` are design-tool exports. Each is one HTML file
holding every screen of a tour: a `<helmet>` style block, an inline
`<svg width="0" height="0">` sprite of icon symbols, and one self-contained
393x852 `<div data-screen-label="...">` per screen. Everything inside a screen
is inline styles, so a screen — or any element of it — renders identically on
its own as long as it keeps the sprite, the helmet style, the `--sf` / `--mono`
font variables and a `<base>` so `icons/*.svg` resolve.

This exists so the screenshots attached to the migration tickets are generated
rather than cropped by hand: re-run it after the design changes and the tickets
can be re-attached from the same source of truth.

Examples
--------
    # the whole screen
    Scripts/render_design_card.py "3a · О приложении" -o about.png

    # the header card alone (content[0]), on its own canvas
    Scripts/render_design_card.py "3a · О приложении" -p 3.0 -o header.png

    # one menu tile, in the width its grid column gives it
    Scripts/render_design_card.py "3a · О приложении" -p 3.1.0 -w 174.5 -o tile.png

`--path` is a dot-separated list of child indices starting at the screen
element. Element indices are easiest to read off the rendered page with the
browser's inspector; `--list` prints the children of whatever `--path` selects.

Caveat: an element lifted out of a flex or grid parent loses the width that
parent gave it, which is what `--width` is for. Anything that also depended on
the parent's alignment will not survive the lift — render its parent instead.
"""

from __future__ import annotations

import argparse
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile
from html.parser import HTMLParser

CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
CANVAS = "#0E0F12"  # the mockups' own page background
SCREEN_WIDTH = 393  # every screen card is an iPhone-sized box
SCREEN_HEIGHT = 852

VOID_ELEMENTS = {"area", "base", "br", "col", "embed", "hr", "img", "input",
                 "link", "meta", "param", "source", "track", "wbr"}

FONT_VARS = (
    "--sf:-apple-system,'SF Pro Text','SF Pro Display',"
    "'Helvetica Neue',Helvetica,Arial,sans-serif;"
    "--mono:ui-monospace,'SF Mono',SFMono-Regular,Menlo,monospace;"
)


class ElementSpans(HTMLParser):
    """Record the source span of every element, so one can be cut out verbatim.

    Re-serialising a parsed tree would reformat the markup and risk changing how
    it renders; slicing the original text cannot.
    """

    def __init__(self, text: str) -> None:
        super().__init__(convert_charrefs=False)
        self.text = text
        self.offsets: list[int] = []
        pos = 0
        for line in text.splitlines(keepends=True):
            self.offsets.append(pos)
            pos += len(line)
        self.spans: list[tuple[int, int, int]] = []  # (start, end, depth)
        self._open: list[tuple[int, int]] = []
        self._depth = 0

    def _offset(self) -> int:
        line, col = self.getpos()
        return self.offsets[line - 1] + col

    def handle_starttag(self, tag, attrs):
        if tag in VOID_ELEMENTS:
            return
        self._open.append((self._offset(), self._depth))
        self._depth += 1

    def handle_endtag(self, tag):
        if not self._open:
            return
        start, depth = self._open.pop()
        self._depth = depth
        end = self.text.index(">", self._offset()) + 1
        self.spans.append((start, end, depth))

    def children_of(self, start: int, end: int, depth: int) -> list[tuple[int, int, int]]:
        kids = [s for s in self.spans
                if s[2] == depth + 1 and start < s[0] and s[1] <= end]
        return sorted(kids)


def parse_source(path: pathlib.Path) -> tuple[str, str, str]:
    """Return the file text, its icon sprite and its helmet style block."""
    text = path.read_text(encoding="utf-8")
    sprite = re.search(r'<svg width="0" height="0".*?</svg>', text, re.S)
    helmet = re.search(r"<helmet>.*?<style>(.*?)</style>", text, re.S)
    if sprite is None or helmet is None:
        sys.exit(f"{path.name} does not look like a design-tool export")
    return text, sprite.group(0), helmet.group(1)


def find_screen(text: str, label: str) -> tuple[int, int, int]:
    pattern = re.compile(r"<[a-zA-Z][^>]*data-screen-label=\"" + re.escape(label) + "\"")
    match = pattern.search(text)
    if match is None:
        labels = sorted(set(re.findall(r'data-screen-label="([^"]*)"', text)))
        sys.exit("no screen %r; this file has:\n  %s" % (label, "\n  ".join(labels)))
    return match.start(), match.end(), 0


def descend(spans: ElementSpans, span: tuple[int, int, int],
            path: list[int]) -> tuple[int, int, int]:
    for step in path:
        kids = spans.children_of(*span)
        if step >= len(kids):
            sys.exit(f"element has {len(kids)} children, asked for index {step}")
        span = kids[step]
    return span


PAGE = """<!DOCTYPE html>
<html><head><meta charset="utf-8">
<base href="{base}">
<style>{helmet}</style>
<style>
  html, body {{ margin:0; padding:0; background:{canvas}; }}
  .stage {{ width:max-content; padding:{pad}px; background:{canvas};
            {fonts} font-family:var(--sf); }}
  .slot {{ width:{width}px; display:grid; align-content:start; }}
</style></head>
<body><div class="stage">{sprite}<div class="slot">{element}</div></div></body></html>
"""


def main() -> None:
    here = pathlib.Path(__file__).resolve().parent.parent
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("label", help='screen label, e.g. "3a · О приложении"')
    ap.add_argument("-f", "--file", default="docs/design/Awake Green Combo.dc.html",
                    help="mockup file, relative to the repository root")
    ap.add_argument("-p", "--path", default="",
                    help="dot-separated child indices into the screen, e.g. 3.1.0")
    ap.add_argument("-w", "--width", type=float,
                    help="width the element is given, in CSS px "
                         "(default: the screen's own 393)")
    ap.add_argument("--pad", type=int,
                    help="canvas padding in CSS px (default: 0 for a whole "
                         "screen, 32 for an element)")
    ap.add_argument("-s", "--scale", type=int, default=2, help="device scale factor")
    ap.add_argument("-l", "--list", action="store_true",
                    help="list the children of the selected element and exit")
    ap.add_argument("-o", "--out", help="PNG to write")
    args = ap.parse_args()

    source = (here / args.file) if not pathlib.Path(args.file).is_absolute() \
        else pathlib.Path(args.file)
    if not source.exists():
        sys.exit(f"no such file: {source}")

    text, sprite, helmet = parse_source(source)
    spans = ElementSpans(text)
    spans.feed(text)

    screen = find_screen(text, args.label)
    # find_screen only locates the start tag; take the recorded span that begins there
    screen = next(s for s in sorted(spans.spans) if s[0] == screen[0])

    path = [int(p) for p in args.path.split(".") if p != ""]
    span = descend(spans, screen, path)

    if args.list:
        for i, kid in enumerate(spans.children_of(*span)):
            style = re.search(r'style="([^"]*)"', text[kid[0]:kid[1]])
            head = (style.group(1)[:72] if style else "")
            print(f"[{i}] {head}")
        return

    if args.out is None:
        sys.exit("--out is required unless --list is given")

    is_whole_screen = not path
    width = args.width if args.width is not None else SCREEN_WIDTH
    pad = args.pad if args.pad is not None else (0 if is_whole_screen else 32)

    page = PAGE.format(
        base=source.parent.as_uri() + "/",
        helmet=helmet,
        canvas=CANVAS,
        pad=pad,
        fonts=FONT_VARS,
        width=width,
        sprite=sprite,
        element=text[span[0]:span[1]],
    )

    out = pathlib.Path(args.out).resolve()
    with tempfile.TemporaryDirectory() as tmp:
        html = pathlib.Path(tmp) / "page.html"
        html.write_text(page, encoding="utf-8")
        # Chrome sizes the shot by the window, not the content, so the window is
        # the element's own box plus the canvas padding.
        window_w = round(width + pad * 2)
        window_h = (SCREEN_HEIGHT + pad * 2) if is_whole_screen else 4000
        subprocess.run(
            [CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars",
             "--allow-file-access-from-files", "--virtual-time-budget=4000",
             f"--force-device-scale-factor={args.scale}",
             f"--window-size={window_w},{window_h}",
             f"--screenshot={out}", html.as_uri()],
            check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
        )

    if not is_whole_screen:
        trim(out)
    print(f"{out}  {describe(out)}")


def trim(png: pathlib.Path) -> None:
    """Cut the empty canvas below an element off a fixed-height window shot."""
    try:
        from PIL import Image
    except ImportError:
        return  # the shot is still correct, just taller than it needs to be
    image = Image.open(png)
    background = Image.new(image.mode, image.size, image.getpixel((0, 0)))
    box = _difference_box(image, background)
    if box:
        top, bottom = box[1], box[3]
        # Leave as much canvas below the element as the page left above it.
        image.crop((0, 0, image.width, min(image.height, bottom + top))) \
             .save(png, optimize=True)


def _difference_box(image, background):
    from PIL import ImageChops
    return ImageChops.difference(image, background).getbbox()


def describe(png: pathlib.Path) -> str:
    size = png.stat().st_size
    try:
        from PIL import Image
        with Image.open(png) as image:
            return f"{image.width}x{image.height}  {size // 1024} KB"
    except ImportError:
        return f"{size // 1024} KB"


if __name__ == "__main__":
    if shutil.which(CHROME) is None and not pathlib.Path(CHROME).exists():
        sys.exit("Google Chrome is required to render the mockups")
    main()

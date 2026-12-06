# Awake v2 design source — vendored copy

A byte-identical copy of the v2 design, taken out of Claude artifact
`cd93b353-c66c-4ad4-97b1-80bcdf9a4e78`, version `1796561686-d5f9`, on 2026-12-06.

**The artifact is still where the design is edited. This folder is the copy that outlives it.**
The design has already moved house once: it began in a standalone Claude Design project,
`c668bd3e-c8f8-4c1b-b73c-4cc78c8c4ea9`, read through a `DesignSync` tool, and both the project
and the tool are gone. A design that exists only inside one Claude surface is a single point of
failure, which is why phase 0 of
[the migration plan](../superpowers/plans/2026-12-06-swiftui-migration.md) is to vendor it.

| File | Holds |
|---|---|
| `Awake Green Combo.dc.html` | **The accepted assembly.** Twelve screens, each tagged `data-screen-label`, across tours 3, 4 and 5. Tour `3a` is the chosen variant — the only one covering every screen |
| `Awake Design System.dc.html` | The system itself: eight sections numbered `01`–`08` — colour, type, radii and rhythm, host status, components, icons, rules, contrast audit. In Russian. A section's number is a `<span>` on the line *above* its `<h2>`, so find a section by its `<!-- ═══ ТИТУЛ ═══ -->` banner; `08 «Контраст»`, the audit, is the one with no banner |
| `Awake Components.dc.html` | The components lifted out of the assembly, seven sections |
| `Awake Conflicts.dc.html` | The seven questions the assembly left open. **All seven are settled** — the answers live in the design document under "Resolved on 2026-12-06", not in this file, which still reads as open |
| `Awake iOS 26 Redesign.dc.html` | Tours 1 and 2 (`1a`–`1c`, `2a`–`2e`), frozen. Kept for the record and never edited |
| `icons/*.svg` | The device and UI icons the mockups use, plus `owl.svg`, the app logo |
| `design-project-notes.md` | The artifact's own index, verbatim: which variants are frozen, and the palette as it came out of the contrast audit, with the reasoning per value |
| `MANIFEST.sha256` | Hash of every file above, as exported. `shasum -c MANIFEST.sha256` from this directory |

The screens tour `3a` carries, which is what gets built:
`Хосты`, `Новый хост`, `Иконка`, `О приложении`, `Поддержать`, `Новая группа`. The last is out
of v2 — the design document says why groups are deferred.

## Reading one of these files

Every `.dc.html` carries an inline `<svg width="0" height="0">` sprite of `<symbol id="ic-…">`
icon definitions. It sits on a single line and is a quarter to a third of the file, so strip it
or the markup is buried under path data:

```bash
grep -v 'svg width="0"' "docs/design/Awake Green Combo.dc.html" > /tmp/green-combo.html
```

That takes `Awake Green Combo.dc.html` from 188 KB to 147 KB and leaves every other line
untouched. Icons render as `<svg><use href="#ic-…">` rather than through a CSS `mask`, because
masks do not survive the design tool's screenshot and export pipeline.

## Rendering a screen to PNG

`Scripts/render_design_card.py` renders a screen, or any element inside it, out of
these files with headless Chrome. The screenshots attached to the migration tickets
come from it, so they can be regenerated rather than re-cropped when the design moves.

```bash
Scripts/render_design_card.py "3a · О приложении" -o about.png          # the whole screen
Scripts/render_design_card.py "3a · О приложении" --list              # its children
Scripts/render_design_card.py "3a · О приложении" -p 3.0 -w 361 -o header.png
```

`--path` walks child indices from the screen element down; `--list` prints the
children of whatever it selects, which is how you find the next index. An element
lifted out of a flex or grid parent loses the width that parent gave it, so pass
`--width`.

The render uses each `var(--name, #fallback)` fallback, because `support.js`, which
supplies the theme variables, is not part of the export. That is the dark theme, and
it is the right picture — but a few fallbacks are stale, so take colours from the
asset catalogue, never from the pixels.

## Checking the copy against the artifact

`shasum -c MANIFEST.sha256` only proves this copy is intact. To find out whether the artifact
has moved on, list its files — `list_files` reports a `sha256` per file — and compare against
the same manifest. A differing hash means the design changed and this copy is stale: re-vendor
that file, and work out what the change means for `docs/superpowers/specs/` before building
against it. Both the palette and the host-status states have already been revised once
mid-implementation.

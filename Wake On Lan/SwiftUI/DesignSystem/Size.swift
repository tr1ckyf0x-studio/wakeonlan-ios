//
//  Size.swift
//  Wake on LAN
//

import CoreGraphics

/// Fixed box dimensions, snapped to ``Grid``.
///
/// This is where a component's own dimensions live. There is no per-component metrics file: a
/// value the design draws for one element is still part of the system, and keeping it here is what
/// makes the question "what sizes does this app use?" answerable from one place.
///
/// Design-system rule 6 sets the minimum tap target at 44; every interactive height here clears it.
///
/// Glyph sizes are listed as sizes rather than as type, even though they are applied as a font
/// size: an SF Symbol is a box in the layout, and the design draws it on the grid with everything
/// else.
enum Size {
    // MARK: - Rows and bars

    /// 56 — a single-line list row. The design draws 54.
    static let listRowSingleLine = Grid.x(14)
    /// 48 — the navigation bar. The design draws 46.
    static let navigationBar = Grid.x(12)
    /// 20 — the device icon in a list row.
    static let deviceIcon = Grid.x(5)
    /// 8 — the host status dot, at every size the design draws it in a row. The design draws 9.
    static let statusDot = Grid.x(2)

    // MARK: - Buttons

    /// 56 — the screen's main button. The design draws 54.
    static let primaryButton = Grid.x(14)
    /// 16 — the glyph in the main button.
    static let buttonGlyph = Grid.x(4)
    /// 12 — the glyph in a compact button. The design draws 13.
    static let compactButtonGlyph = Grid.x(3)

    // MARK: - Menu tile

    /// 124 — the content of a menu tile, which is what fixes its height. The tile itself comes out
    /// at 156: this, plus ``Spacing/cardPadding`` twice, with the outline drawn inside.
    static let menuTileContent = Grid.x(31)
    /// 40 — the chip behind a menu tile's glyph. The design draws 38.
    static let menuTileChip = Grid.x(10)
    /// 20 — the glyph inside that chip. The design draws 19.
    static let menuTileGlyph = Grid.x(5)
}

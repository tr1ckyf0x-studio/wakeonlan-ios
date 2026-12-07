//
//  Size.swift
//  Wake on LAN
//

import CoreGraphics

/// Fixed squares and control heights, in steps of ``Grid``.
///
/// Sparse on purpose: these are the four the design actually draws, and inventing steps between
/// them would describe a scale the design does not have. ``xs`` sits far below the rest because a
/// status dot is a mark rather than a control.
///
/// A dimension that belongs to one component and matches none of these is a sign that the layout
/// should produce it rather than state it — a menu tile's height, for instance, comes out of its
/// content and the row it sits in, and appears nowhere as a number.
enum Size {
    /// 8 — the host status dot.
    static let xs = Grid.x(2)
    /// 40 — a small square control: the chip behind a glyph.
    static let s = Grid.x(10)
    /// 48 — the navigation bar.
    static let m = Grid.x(12)
    /// 56 — a single-line list row, and the screen's main button.
    static let l = Grid.x(14)
}

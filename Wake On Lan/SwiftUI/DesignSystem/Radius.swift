//
//  Radius.swift
//  Wake on LAN
//

import CoreGraphics

/// The corner radii of design-system section 03, snapped to ``Grid``.
///
/// The design draws eight; on the grid they become five. A keyboard key (6) and a pill (9) are
/// both 8, an icon tile (12) and a chip (13) are both 12, a form field (22) and a sheet (24) are
/// both 24. Those merges are the point rather than a loss: the pairs were a point or two apart
/// because the mockups were drawn by eye, and a system that keeps both has to explain which is
/// which every time it is used.
///
/// A name here is a label, not a licence. If the design draws 24 for something, use ``card``,
/// whatever that element is called — matching by value is reuse, not a violation.
enum Radius {
    /// 8 — a keyboard key, a pill, a small badge.
    static let key = Grid.x(2)
    /// 12 — an icon tile, a chip, a segment.
    static let tile = Grid.x(3)
    /// 16 — a group of rows, and a button.
    static let group = Grid.x(4)
    /// 24 — a card, a form field, a sheet.
    static let card = Grid.x(6)
    /// 32 — the extra-large icon on the about screen.
    static let iconXL = Grid.x(8)
}

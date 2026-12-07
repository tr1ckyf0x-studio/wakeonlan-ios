//
//  Spacing.swift
//  Wake on LAN
//

import CoreGraphics

/// The spacing of design-system section 03, snapped to ``Grid``.
///
/// Where the design writes a range it collapses to the grid value nearest the range's middle, so
/// the 14–18 the mockups use inside a card is one number here. Several names resolve to the same
/// 16: that is deliberate. The name records why the gap is there, so that moving one of them later
/// moves only that one.
enum Spacing {
    /// 4 — between a title and the subtitle under it.
    static let titleToSubtitle = Grid.x(1)

    /// 8 — from a section heading down to the group it introduces.
    static let sectionHeaderToGroup = Grid.x(2)

    /// 8 — above and below a compact button's label. The design draws 9.
    static let compactButtonVertical = Grid.x(2)

    /// 16 — left and right of a compact button's label.
    static let compactButtonHorizontal = Grid.x(4)

    /// 12 — between two cards, and between a row's status dot, icon and text.
    static let betweenCards = Grid.x(3)

    /// 12 — between a button's icon and its title.
    static let buttonLabel = Grid.x(3)

    /// 12 — above and below the content of a two-line list row. The design draws 11.
    static let listRowVertical = Grid.x(3)

    /// 16 — the screen's own margins.
    static let screenMargin = Grid.x(4)

    /// 16 — padding inside a card. The design draws a 14–18 range, which this is the middle of.
    static let cardPadding = Grid.x(4)

    /// 16 — the leading and trailing padding of a list row. The design draws 14.
    static let listRowHorizontal = Grid.x(4)

    /// 16 — how far a separator inside a group starts from the leading edge, so that it lines up
    /// with the text rather than with the card. The design draws 14.
    static let separatorInset = Grid.x(4)

    /// 20 — from a group down to the next section heading. The design draws a 20–22 range.
    static let groupToNextSection = Grid.x(5)
}

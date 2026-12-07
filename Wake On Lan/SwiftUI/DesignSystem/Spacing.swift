//
//  Spacing.swift
//  Wake on LAN
//

import CoreGraphics

/// The spacing scale, in steps of ``Grid``.
///
/// Steps rather than roles. A name here says how big a gap is, not where it belongs: the design
/// uses 16 as a screen margin, as a card's padding, as a list row's side padding and as the inset
/// of a separator, and four names for one value told the reader nothing while suggesting the four
/// could drift apart. They cannot — they are one step.
///
/// A semantic alias over a step is worth adding only once a role has repeated across two or three
/// screens. None has yet.
///
/// Where the design writes a range it collapses to the step nearest its middle, so the 14–18 the
/// mockups use inside a card is ``m`` here.
enum Spacing {
    /// 4
    static let xxs = Grid.x(1)
    /// 8
    static let xs = Grid.x(2)
    /// 12
    static let s = Grid.x(3)
    /// 16 — the step the design reaches for most often.
    static let m = Grid.x(4)
    /// 20
    static let l = Grid.x(5)
    /// 24
    static let xl = Grid.x(6)
    /// 32
    static let xxl = Grid.x(8)
    /// 48
    static let xxxl = Grid.x(12)
}

//
//  Spacing.swift
//  Wake on LAN
//

import CoreGraphics

extension DesignSystem {
    /// The spacing scale, in steps of ``Grid``.
    ///
    /// Named by step. Several roles share one: a screen margin, a card's padding and a list row's side
    /// padding are all ``m``. A semantic alias earns its place only once a role repeats across screens.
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
}

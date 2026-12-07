//
//  Radius.swift
//  Wake on LAN
//

import CoreGraphics

extension DesignSystem {
    /// The corner-radius scale, in steps of ``Grid``.
    ///
    /// Named by step, so that nothing here claims to belong to one element.
    enum Radius {
        /// 8 — a keyboard key, a pill.
        static let s = Grid.x(2)
        /// 12 — an icon chip, a segment.
        static let m = Grid.x(3)
        /// 16 — a group of rows, a button.
        static let l = Grid.x(4)
        /// 24 — a card, a form field, a sheet.
        static let xl = Grid.x(6)
        /// 32 — the extra-large icon on the about screen.
        static let xxl = Grid.x(8)
    }
}

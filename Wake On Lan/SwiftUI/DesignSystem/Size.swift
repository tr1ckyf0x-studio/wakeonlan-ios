//
//  Size.swift
//  Wake on LAN
//

import CoreGraphics

extension DesignSystem {
    /// Fixed squares and control heights, in steps of ``Grid``.
    ///
    /// Sparse on purpose: these are the ones the design draws. A dimension that fits no step and
    /// belongs to one component is a sign that the layout should produce it rather than state it.
    enum Size {
        /// 8 — the host status dot.
        static let xxs = Grid.x(2)
        /// 32 — the badge on the host icon.
        static let xs = Grid.x(8)
        /// 40 — a small square control, such as the chip behind a glyph.
        static let s = Grid.x(10)
        /// 48 — the navigation bar.
        static let m = Grid.x(12)
        /// 56 — a single-line list row, and the screen's main button.
        static let l = Grid.x(14)
        /// 76 — the app icon on the about screen.
        static let xl = Grid.x(19)
        /// 104 — the host icon on the form.
        static let xxl = Grid.x(26)
    }
}

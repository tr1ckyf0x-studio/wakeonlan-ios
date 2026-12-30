//
//  IconSize.swift
//  Wake on LAN
//

import CoreGraphics

extension DesignSystem {
    /// The glyph scale, in steps of ``Grid``.
    ///
    /// A scale of its own because an icon is measured against the text beside it, not against the
    /// layout around it. Applied as a font size, never through `.resizable()`, which scales the
    /// vector's stroke along with its box.
    enum IconSize {
        /// 12 — in a compact button.
        static let s = Grid.x(3)
        /// 16 — in the screen's main button.
        static let m = Grid.x(4)
        /// 20 — a device icon in a list row, a menu tile's glyph.
        static let l = Grid.x(5)
        /// 24 — a glyph alone in its cell, as in the icon picker.
        static let xl = Grid.x(6)
        /// 52 — the host icon on the form.
        static let xxl = Grid.x(13)
    }
}

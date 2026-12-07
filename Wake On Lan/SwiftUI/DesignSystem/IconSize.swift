//
//  IconSize.swift
//  Wake on LAN
//

import CoreGraphics

/// The glyph scale, in steps of ``Grid``.
///
/// Icons have their own scale because they are measured against the text beside them rather than
/// against the layout: the design draws a 12 pt glyph next to a 13 pt label and a 20 pt glyph above
/// a 16 pt title, and neither follows from the spacing steps around them.
///
/// Applied as a font size — `.font(.system(size: IconSize.l, weight: .semibold))` — rather than
/// through `.resizable().frame(…)`, which scales the vector's stroke along with its box and takes
/// the glyph out of proportion with everything else on the screen.
enum IconSize {
    /// 12 — in a compact button.
    static let s = Grid.x(3)
    /// 16 — in the screen's main button.
    static let m = Grid.x(4)
    /// 20 — a device icon in a list row, a menu tile's glyph.
    static let l = Grid.x(5)
}

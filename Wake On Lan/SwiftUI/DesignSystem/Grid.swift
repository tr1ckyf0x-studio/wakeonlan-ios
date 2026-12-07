//
//  Grid.swift
//  Wake on LAN
//

import CoreGraphics

/// The 4 pt grid every geometric value in the design system sits on.
///
/// Radii, spacing and box dimensions are all multiples of ``step``, and they are written as
/// ``x(_:)`` rather than as plain numbers so that an off-grid value cannot be added without
/// noticing. The design itself was drawn in CSS by eye and does not obey the grid — of the 297
/// radii in the mockups, 219 miss it — so values are snapped to the nearest multiple as each one
/// enters the system, and the mockup is corrected to match. A snap collapses names that used to
/// differ by a point or two: a chip and an icon tile are both 12 now, a form field and a sheet
/// are both 24.
///
/// Three kinds of value are deliberately **not** on the grid, because the grid is about layout:
///
/// - stroke widths — see ``Stroke``. A 1 pt hairline and a 2 pt ring are weights, not distances,
///   and rounding them to 4 would erase the distinction the design draws with them.
/// - type sizes — see ``TextStyle``. The type scale has its own steps (11, 13, 17 …) and matches
///   what iOS itself uses; forcing it onto multiples of 4 would wreck it.
/// - opacities and durations — see ``Motion``. Neither is a length.
enum Grid {
    /// The grid step: 4 pt.
    static let step: CGFloat = 4

    /// `count` steps of the grid — `x(4)` is 16 pt.
    static func x(_ count: Int) -> CGFloat {
        step * CGFloat(count)
    }
}

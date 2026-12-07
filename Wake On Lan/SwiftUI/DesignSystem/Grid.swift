//
//  Grid.swift
//  Wake on LAN
//

import CoreGraphics

extension DesignSystem {
    /// The 4 pt grid every geometric value in the design system sits on.
    ///
    /// Values are written as ``x(_:)`` rather than as plain numbers, so that an off-grid one cannot be
    /// added without noticing. Stroke weights, type sizes, opacities and durations are off the grid on
    /// purpose; the design document says why.
    enum Grid {
        /// The grid step: 4 pt.
        static let step: CGFloat = 4

        /// `count` steps of the grid — `x(4)` is 16 pt.
        static func x(_ count: Int) -> CGFloat {
            step * CGFloat(count)
        }
    }
}

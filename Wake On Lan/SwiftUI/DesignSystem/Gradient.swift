//
//  Gradient.swift
//  Wake on LAN
//

import SwiftUI

extension DesignSystem {
    /// The gradient fills of the design system, colour and geometry together.
    enum Gradient {
        /// `linear-gradient(150deg, accent 26 %, transparent 70 %)`, over the card's own fill — the
        /// header of the about screen.
        ///
        /// The unit points carry that card's 361 × 110 proportions: a CSS angle is angle-true while
        /// `UnitPoint` is box-relative, so the same values lean at a different angle on a box of
        /// another shape. They come from the CSS gradient line, whose length is `|W·sin a| + |H·cos a|`.
        static let aboutHeader = LinearGradient(
            stops: [
                .init(color: Color(.DesignSystem.gradientAccent), location: 0),
                .init(color: .clear, location: 0.7)
            ],
            startPoint: UnitPoint(x: 0.309, y: -0.586),
            endPoint: UnitPoint(x: 0.691, y: 1.586)
        )
    }
}

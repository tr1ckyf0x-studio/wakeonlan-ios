//
//  Shadow.swift
//  Wake on LAN
//

import SwiftUI

extension DesignSystem {
    /// The shadows of design-system section 01, colour and geometry together.
    ///
    /// CSS blur is 2σ where a SwiftUI radius is σ, so every blur is halved and then snapped to
    /// ``Grid``. CSS spread has no SwiftUI equivalent and is dropped.
    struct Shadow {
        let color: Color
        let radius: CGFloat
        let offsetY: CGFloat

        /// No shadow. A state that casts none still carries the modifier, so that moving between
        /// states does not change the view's identity.
        static let hidden = Self(color: .clear, radius: 0, offsetY: 0)

        /// `0 12px 30px -12px accent 75%` — the screen's main button, and an accent menu tile.
        ///
        /// Both the radius and `ShadowAccent`'s alpha stand in for the spread, which SwiftUI cannot
        /// express. The design shrinks the shadow by 12 pt before blurring it; reproducing the blur
        /// alone put the halo 1.6 times further out and twice as bright as the mockup renders it.
        /// Measured against that render: the radius two steps down matches the reach, and 38 % in
        /// place of the design's 75 % matches the brightness.
        static let accent = Self(
            color: Color(.DesignSystem.shadowAccent),
            radius: Grid.x(2),
            offsetY: Grid.x(3)
        )

        /// `0 34px 74px -26px` — under a sheet.
        static let sheet = Self(
            color: Color(.DesignSystem.shadowSheet),
            radius: Grid.x(9),
            offsetY: Grid.x(9)
        )

        /// `0 0 10px` around the dot of a host that answered. `StatusGlow` is transparent on light.
        static let statusGlow = Self(
            color: Color(.DesignSystem.statusGlow),
            radius: Grid.x(1),
            offsetY: 0
        )
    }
}

extension View {
    /// Applies a design-system shadow, colour and geometry together.
    func shadow(_ shadow: DesignSystem.Shadow) -> some View {
        self.shadow(color: shadow.color, radius: shadow.radius, y: shadow.offsetY)
    }
}

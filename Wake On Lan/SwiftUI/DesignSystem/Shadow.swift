//
//  Shadow.swift
//  Wake on LAN
//

import SwiftUI

/// The shadows of design-system section 01, geometry included.
///
/// The asset catalogue can hold a shadow's colour but not its offset or blur, so the two halves of
/// each token meet here. CSS blur is 2σ where a SwiftUI shadow radius is σ, so every blur is
/// halved, and the result is then snapped to ``Grid`` like any other length. CSS spread has no
/// SwiftUI equivalent and is dropped, which makes each shadow reach slightly further than the
/// design draws it.
struct Shadow {
    let color: Color
    let radius: CGFloat
    let offsetY: CGFloat

    /// `0 12px 30px -12px accent 75%` — under the screen's main button, and under an accent menu
    /// tile. The tile's own `0 14px 34px -14px` was within two points of this one and is now drawn
    /// the same way in the design: a second accent shadow was a difference nobody could see.
    static let accent = Self(
        color: Color(.DesignSystem.shadowAccent),
        radius: Grid.x(4),
        offsetY: Grid.x(3)
    )

    /// `0 34px 74px -26px` — under a sheet.
    static let sheet = Self(
        color: Color(.DesignSystem.shadowSheet),
        radius: Grid.x(9),
        offsetY: Grid.x(9)
    )

    /// `0 0 10px` around the dot of a host that answered. `StatusGlow` is transparent on the light
    /// theme, where the design turns the glow off.
    static let statusGlow = Self(
        color: Color(.DesignSystem.statusGlow),
        radius: Grid.x(1),
        offsetY: 0
    )
}

extension View {
    /// Applies a design-system shadow, colour and geometry together.
    func shadow(_ shadow: Shadow) -> some View {
        self.shadow(color: shadow.color, radius: shadow.radius, y: shadow.offsetY)
    }
}

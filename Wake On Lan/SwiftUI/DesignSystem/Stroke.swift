//
//  Stroke.swift
//  Wake on LAN
//

import CoreGraphics

extension DesignSystem {
    /// Line weights. **Off ``Grid`` on purpose**: a weight is not a distance, and rounding these to
    /// multiples of 4 would erase the distinction the design draws with them.
    enum Stroke {
        /// 1 — a separator, an outline, and the status dot's ring when there is nothing to poll.
        static let thin: CGFloat = 1
        /// 2 — the status dot's ring while a host is being polled or woken.
        static let thick: CGFloat = 2
    }
}

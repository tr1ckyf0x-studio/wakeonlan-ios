//
//  Stroke.swift
//  Wake on LAN
//

import CoreGraphics

/// Line weights. **Off the grid on purpose** — see ``Grid``.
///
/// A stroke is a weight, not a distance: the design separates "asking" from "cannot ask" by
/// drawing a 2 pt ring against a 1 pt one, and rounding either to a multiple of 4 would erase the
/// distinction and swallow the shape. They live in their own type so that the exception is visible
/// rather than hidden among values that do obey the grid.
///
/// These are points rather than pixels, as the design draws them.
enum Stroke {
    /// 1 — a hairline separator or outline.
    static let hairline: CGFloat = 1
    /// 1 — the status dot's ring when there is nothing to poll. Thinner on purpose: section 04
    /// separates "asking" from "cannot ask" by ring weight as well as by motion.
    static let statusRingIdle: CGFloat = 1
    /// 2 — the status dot's ring while a host is being polled or woken.
    static let statusRingPolling: CGFloat = 2
}

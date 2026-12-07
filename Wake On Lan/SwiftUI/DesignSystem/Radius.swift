//
//  Radius.swift
//  Wake on LAN
//

import CoreGraphics

/// The corner-radius scale, in steps of ``Grid``.
///
/// The design draws eight radii; on the grid they become five, and the merges are the point. A
/// keyboard key (6) and a pill (9) are both ``s``; an icon tile (12) and a chip (13) are both
/// ``m``; a form field (22) and a sheet (24) are both ``xl``. The pairs were a point or two apart
/// because the mockups were drawn by eye, and a system that keeps both has to explain which is
/// which every time it is used.
///
/// Named by step rather than by role, so that nothing here claims to belong to one element.
enum Radius {
    /// 8
    static let s = Grid.x(2)
    /// 12
    static let m = Grid.x(3)
    /// 16
    static let l = Grid.x(4)
    /// 24
    static let xl = Grid.x(6)
    /// 32
    static let xxl = Grid.x(8)
}

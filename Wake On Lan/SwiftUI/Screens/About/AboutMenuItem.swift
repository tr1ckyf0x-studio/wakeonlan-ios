//
//  AboutMenuItem.swift
//  Wake On LAN
//
//  Created by Vladislav Lisianskii on 7. 12. 2026..
//  Copyright © 2026 Vladislav Lisianskii. All rights reserved.
//

import SwiftUI

/// The four actions of the about screen's menu, in the order the design draws them.
///
/// A case is the name of an action, not the action itself: ``TileGrid`` hands one back when a
/// tile is pressed, and the screen decides what it means. `allCases` is therefore the grid's array,
/// and adding a case breaks the screen's `switch` until it has somewhere to go.
enum AboutMenuItem: CaseIterable, Identifiable {
    case rate, sourceCode, share, donate

    var id: Self { self }
}

//
//  ToolbarContent+WithoutGlass.swift
//  Wake On LAN
//
//  Created by Vladislav Lisianskii on 26. 12. 2026..
//  Copyright © 2026 Vladislav Lisianskii. All rights reserved.
//

import SwiftUI

extension ToolbarContent {
    /// Drops the glass capsule iOS 26 draws behind a bar button.
    @ToolbarContentBuilder
    func withoutGlass() -> some ToolbarContent {
        if #available(iOS 26, *) {
            sharedBackgroundVisibility(.hidden)
        } else {
            self
        }
    }
}

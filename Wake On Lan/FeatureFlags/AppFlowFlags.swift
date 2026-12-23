//
//  AppFlowFlags.swift
//  Wake on LAN
//
//  Created by Vladislav Lisianskii on 23. 12. 2026..
//  Copyright © 2026 Vladislav Lisianskii. All rights reserved.
//

/// Which `ProvidesAppFlowFlags` this build answers with: the debug menu's in Debug, the shipped default in Release.
@MainActor
enum AppFlowFlags {
    static var current: any ProvidesAppFlowFlags {
        #if DEBUG
        DebugAppDelegatePlugin.shared.toggles
        #else
        DefaultAppFlowFlags()
        #endif
    }
}

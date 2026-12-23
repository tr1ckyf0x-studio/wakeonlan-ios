//
//  SystemURLOpener.swift
//  Wake on LAN
//
//  Created by Vladislav Lisianskii on 23. 12. 2026..
//  Copyright © 2026 Vladislav Lisianskii. All rights reserved.
//

import SharedProtocolsAndModels
import UIKit

/// Opens a URL through `UIApplication`.
///
/// Exists because `UIApplication`'s own `OpensURL` conformance is inferred main-actor isolated under
/// `SWIFT_APPROACHABLE_CONCURRENCY`, and an `any OpensURL` built from an isolated conformance cannot
/// be handed back by a `Factory` closure, which is nonisolated. This type conforms nonisolated and
/// steps onto the main actor where the work actually happens.
struct SystemURLOpener: OpensURL {
    func open(url: URL) {
        MainActor.assumeIsolated {
            UIApplication.shared.open(url)
        }
    }
}

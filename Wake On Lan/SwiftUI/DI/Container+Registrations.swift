//
//  Container+Registrations.swift
//  Wake On LAN
//
//  Created by Vladislav Lisianskii on 22. 12. 2026..
//  Copyright © 2026 Vladislav Lisianskii. All rights reserved.
//

import FactoryKit
import SharedProtocolsAndModels

/// What the SwiftUI half resolves through the container.
///
/// The UIKit half does not use this. Its dependencies are built inside each VIPER `Factory`, mostly
/// from `.shared` weak singletons, and those screens are being deleted rather than rewired — so the
/// two mechanisms live side by side until the last one goes.
extension Container {
    /// The app's own bundle, decoded once per process.
    ///
    /// The value rather than its provider: `BundleInfoProvider.fetchBundleInfo()` reads and decodes
    /// `Info.plist` on every call and traps when it cannot, so a view that asked for the provider
    /// would pay that on every render.
    var bundleInfo: Factory<BundleInfo> {
        Factory(self) {
            BundleInfoProvider().fetchBundleInfo()
        }
        .singleton
    }

    /// How a screen opens a URL. See ``SystemURLOpener`` for why it is not `UIApplication` itself.
    var urlOpener: Factory<any OpensURL> {
        Factory(self) {
            SystemURLOpener()
        }
    }
}

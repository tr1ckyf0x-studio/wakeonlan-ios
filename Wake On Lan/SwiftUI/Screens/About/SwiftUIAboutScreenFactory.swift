//
//  SwiftUIAboutScreenFactory.swift
//  Wake on LAN
//
//  Created by Vladislav Lisianskii on 23. 12. 2026..
//  Copyright © 2026 Vladislav Lisianskii. All rights reserved.
//

import RouteComposer
import SwiftUI

/// Builds the SwiftUI about screen for RouteComposer, behind `swiftUIAboutScreen`.
///
/// Imports `RouteComposer` alone on purpose: `FactoryKit` declares a `Factory` of its own, and a
/// file importing both has to spell the module out at every mention of the name.
@MainActor
final class SwiftUIAboutScreenFactory {
    typealias Context = Void?

    private let router: AboutScreenRoutes

    // MARK: - Init

    init(router: AboutScreenRoutes) {
        self.router = router
    }
}

// MARK: - Factory

extension SwiftUIAboutScreenFactory: Factory {
    func build(with context: Context) -> UIHostingController<AboutScreenView> {
        // Captured strongly: the factory is the screen's way back to the router, and RouteComposer
        // drops its own reference once the screen is pushed. It holds nothing but that router.
        let openDonate: @MainActor () -> Void = { [self] in
            navigate(to: router.openDonate())
        }

        return UIHostingController(rootView: AboutScreenView(onDonate: openDonate))
    }
}

// MARK: - Navigates

extension SwiftUIAboutScreenFactory: Navigates { }

//
//  Routes+HostList.swift
//  Wake on LAN
//
//  Created by Dmitry Stavitsky on 11.11.2022.
//  Copyright © 2022 Vladislav Lisianskii. All rights reserved.
//

import CoreDataService
import RouteComposer

@MainActor
extension WOLRouter {
    /// Navigates to `AddHost` screen.
    public func openAddHost(with host: Host?) -> Route {
        Route { completion in
            try? defaultRouter.navigate(
                to: defaultStepRoutePushAction(factory: AddHostFactory(router: self)),
                with: host,
                animated: true,
                completion: completion
            )
        }
    }

    /// Navigates to `About` screen — the SwiftUI one behind `swiftUIAboutScreen`, the UIKit one
    /// otherwise.
    public func openAbout() -> Route {
        Route { completion in
            if AppFlowFlags.current.isSwiftUIAboutScreenEnabled {
                pushAbout(SwiftUIAboutScreenFactory(router: self), completion: completion)
            } else {
                pushAbout(AboutScreenFactory(router: self), completion: completion)
            }
        }
    }

    /// Pushes whichever about screen was chosen.
    ///
    /// A function rather than one expression with a conditional factory: `defaultStepRoutePushAction`
    /// is generic over the factory, so the two branches produce different step types that no single
    /// expression can hold.
    private func pushAbout<F: Factory>(
        _ factory: F,
        completion: @escaping (RoutingResult) -> Void
    ) where F.Context == Void? {
        try? defaultRouter.navigate(
            to: defaultStepRoutePushAction(factory: factory),
            with: nil,
            animated: true,
            completion: completion
        )
    }
}

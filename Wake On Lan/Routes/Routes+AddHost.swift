//
//  Routes+AddHost.swift
//  Wake on LAN
//
//  Created by Dmitry Stavitsky on 11.11.2022.
//  Copyright © 2022 Vladislav Lisianskii. All rights reserved.
//

import RouteComposer
import UIKit

@MainActor
extension WOLRouter: AddHostRoutes {
    typealias ChooseIconClassFinder = ClassFinder<ChooseIconFactory.ViewController, ChooseIconFactory.Context>

    /// Navigates to `ChooseIcon` screen.
    public func openChooseIcon(with context: ChooseIconFactory.Context) -> Route {
        Route { completion in
            if AppFlowFlags.current.isSwiftUIChooseIconEnabled {
                presentSwiftUIChooseIcon(with: context, completion: completion)
            } else {
                presentUIKitChooseIcon(with: context, completion: completion)
            }
        }
    }

    private func presentUIKitChooseIcon(with context: ChooseIconFactory.Context, completion: @escaping Route.CompletionHandler) {
        let delegate = SelfSizingBottomSheetModalTransitionDelegate()
        let step = StepAssembly(finder: ChooseIconClassFinder(), factory: ChooseIconFactory(router: self))
            .using(GeneralAction.presentModally(presentationStyle: .custom, transitioningDelegate: delegate))
            .from(GeneralStep.current())
            .assemble()
        try? defaultRouter.navigate(to: step, with: context, animated: true, completion: completion)
    }

    private func presentSwiftUIChooseIcon(with context: ChooseIconFactory.Context, completion: @escaping Route.CompletionHandler) {
        let sheetHeight = SheetHeight()
        let step = StepAssembly(
            finder: ClassFinder<SwiftUIChooseIconFactory.ViewController, SwiftUIChooseIconFactory.Context>(),
            factory: SwiftUIChooseIconFactory(router: self, sheetHeight: sheetHeight)
        )
            .using(
                GeneralAction.presentModally(presentationStyle: .pageSheet) { controller in
                    sheetHeight.attach(to: controller as? UISheetPresentationController)
                }
            )
            .from(GeneralStep.current())
            .assemble()
        try? defaultRouter.navigate(to: step, with: context, animated: true, completion: completion)
    }
}

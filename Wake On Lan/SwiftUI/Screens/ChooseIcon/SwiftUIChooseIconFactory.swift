//
//  SwiftUIChooseIconFactory.swift
//  Wake On LAN
//
//  Created by Vladislav Lisianskii on 30. 12. 2026..
//  Copyright © 2026 Vladislav Lisianskii. All rights reserved.
//

import RouteComposer
import SwiftUI
import WOLSharedProtocolsAndModels

/// Builds the SwiftUI icon picker for RouteComposer, behind `swiftUIChooseIcon`.
@MainActor
final class SwiftUIChooseIconFactory {
    typealias ViewController = UIHostingController<NavigationStack<NavigationPath, ChooseIconScreenView>>
    typealias Context = ChooseIconModuleOutput

    private let router: ChooseIconRoutes
    private let sheetHeight: SheetHeight

    // MARK: - Init

    init(router: ChooseIconRoutes, sheetHeight: SheetHeight) {
        self.router = router
        self.sheetHeight = sheetHeight
    }
}

// MARK: - Factory

extension SwiftUIChooseIconFactory: Factory {
    func build(with context: Context) -> ViewController {
        let close: @MainActor () -> Void = { [self] in
            navigate(to: router.backOrDismiss(animated: true))
        }

        return UIHostingController(
            rootView: NavigationStack {
                ChooseIconScreenView(
                    selectedIcon: HostIcon(systemName: context.selectedIcon.symbol.rawValue) ?? .desktopcomputer,
                    onCancel: close,
                    onDone: { [weak context] icon in
                        context?.chooseIconModuleDidSelectIcon(IconModel(symbol: icon.symbol))
                        close()
                    },
                    onHeightChange: sheetHeight.update
                )
            }
        )
    }
}

// MARK: - Navigates

extension SwiftUIChooseIconFactory: Navigates { }

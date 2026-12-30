//
//  SheetHeight.swift
//  Wake On LAN
//
//  Created by Vladislav Lisianskii on 30. 12. 2026..
//  Copyright © 2026 Vladislav Lisianskii. All rights reserved.
//

import UIKit

/// Carries the height SwiftUI content asks for to the UIKit sheet that shows it.
@MainActor
final class SheetHeight {
    private var value: CGFloat?
    private weak var sheet: UISheetPresentationController?

    func attach(to sheet: UISheetPresentationController?) {
        self.sheet = sheet
        sheet?.prefersGrabberVisible = true
        sheet?.detents = [
            .custom { [weak self] context in
                min(self?.value ?? context.maximumDetentValue, context.maximumDetentValue)
            }
        ]
    }

    func update(_ height: CGFloat) {
        guard height != value else { return }
        value = height
        sheet?.animateChanges { sheet?.invalidateDetents() }
    }
}

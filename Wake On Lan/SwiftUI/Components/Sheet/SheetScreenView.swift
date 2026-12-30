//
//  SheetScreenView.swift
//  Wake On LAN
//
//  Created by Vladislav Lisianskii on 30. 12. 2026..
//  Copyright © 2026 Vladislav Lisianskii. All rights reserved.
//

import SwiftUI

/// One screen of a sheet: scrolls when it has to, and reports the height it would like.
struct SheetScreenView<Content: View>: View {
    let onHeightChange: @MainActor (CGFloat) -> Void
    @ViewBuilder let content: Content

    @State private var contentHeight: CGFloat = 0
    @State private var barHeight: CGFloat = 0

    var body: some View {
        ScrollView {
            // One stack to measure: on several views at once the modifier would report each alone.
            VStack(spacing: .zero) {
                content
            }
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height in
                contentHeight = height
                report()
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .onGeometryChange(for: CGFloat.self) { $0.safeAreaInsets.top } action: { height in
            barHeight = height
            report()
        }
        .onAppear(perform: report)
        .withoutVerticalToolbar()
    }

    private func report() {
        guard contentHeight > 0, barHeight > 0 else { return }
        onHeightChange(contentHeight + barHeight)
    }
}

extension View {
    /// Keeps the bar along the top on iPhone Duo, which otherwise reserves a strip at the side for it.
    @ViewBuilder
    fileprivate func withoutVerticalToolbar() -> some View {
        if #available(iOS 27.1, *) {
            toolbarVerticalBehavior(.disabled)
        } else {
            self
        }
    }
}

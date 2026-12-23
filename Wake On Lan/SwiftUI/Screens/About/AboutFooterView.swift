//
//  AboutFooterView.swift
//  Wake On LAN
//
//  Created by Vladislav Lisianskii on 22. 12. 2026..
//  Copyright © 2026 Vladislav Lisianskii. All rights reserved.
//

import SwiftUI

/// The about screen's footer: the privacy note on its own card, with the copyright beneath it.
///
/// The gap above the card belongs to the screen rather than to the footer. In the design it is
/// the distance from the tile grid, so whatever lays the screen out sets it; adding it here as
/// well would double it.
struct AboutFooterView: View {

    private let text: String
    private let copyrightText: String

    init(text: String, copyrightText: String) {
        self.text = text
        self.copyrightText = copyrightText
    }

    var body: some View {
        VStack(alignment: .leading, spacing: .zero) {
            textBlock
            copyrightBlock
        }
    }

    private var textBlock: some View {
        Text(text)
            .textStyle(.hint)
            .foregroundStyle(Color(.DesignSystem.textSecondary))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(DesignSystem.Spacing.m)
            .background(Color(.DesignSystem.surface), in: shape)
            .overlay {
                shape.strokeBorder(Color(.DesignSystem.hairline), lineWidth: DesignSystem.Stroke.thin)
            }
    }

    private var copyrightBlock: some View {
        Text(copyrightText)
            .textStyle(.monoS)
            .foregroundStyle(Color(.DesignSystem.textTertiary))
            .padding(
                EdgeInsets(
                    top: DesignSystem.Spacing.m,
                    leading: DesignSystem.Spacing.xs,
                    bottom: .zero,
                    trailing: DesignSystem.Spacing.xs,
                )
            )
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: DesignSystem.Radius.xl)
    }
}

// MARK: - Previews

/// Preview only: the footer as the design's card `3a` draws it.
private struct AboutFooterCatalogue: View {
    var body: some View {
        AboutFooterView(
            text: String(localized: .aboutScreenFooterPrivacy),
            copyrightText: String(localized: .aboutScreenFooterCopyright)
        )
        .padding(DesignSystem.Spacing.m)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color(.DesignSystem.background))
    }
}

#Preview("Dark") {
    AboutFooterCatalogue()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    AboutFooterCatalogue()
        .preferredColorScheme(.light)
}

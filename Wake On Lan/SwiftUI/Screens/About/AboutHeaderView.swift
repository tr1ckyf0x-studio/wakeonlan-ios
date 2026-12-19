//
//  AboutHeaderView.swift
//  Wake On LAN
//
//  Created by Vladislav Lisianskii on 19. 12. 2026..
//  Copyright © 2026 Vladislav Lisianskii. All rights reserved.
//

import SwiftUI

/// The about screen's header: the app's logo beside its name, tagline and version.
///
/// The card has no height of its own. The 110 pt the design draws is the mark plus the card's
/// padding, so a fixed height would only be a second place to keep the same number.
struct AboutHeaderView: View {
    private let name: String
    private let tagline: String
    private let version: String

    init(name: String, tagline: String, version: String) {
        self.name = name
        self.tagline = tagline
        self.version = version
    }

    var body: some View {
        HStack(spacing: DesignSystem.Spacing.m) {
            logo
            text
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(DesignSystem.Spacing.m)
        .background {
            shape.fill(Color(.DesignSystem.surface))
            shape.fill(DesignSystem.Gradient.aboutHeader)
        }
        .overlay {
            shape.strokeBorder(Color(.DesignSystem.hairline), lineWidth: DesignSystem.Stroke.thin)
        }
        // One stop, not four: the logo says nothing the name does not, and VoiceOver would
        // otherwise make the reader swipe through the header a line at a time.
        .accessibilityElement(children: .combine)
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: DesignSystem.Radius.xl)
    }

    /// The app's logo on its own plate.
    ///
    /// The artwork reaches the edges of its square, so the plate is clipped together with the
    /// image rather than drawn behind it — `.background(_:in:)` would leave the owl's corners
    /// outside the rounded plate.
    private var logo: some View {
        Image(.DesignSystem.owl)
            .resizable()
            .scaledToFit()
            .frame(width: DesignSystem.Size.xl, height: DesignSystem.Size.xl)
            .background(Color(.DesignSystem.chip))
            .clipShape(.rect(cornerRadius: DesignSystem.Radius.l))
            .accessibilityHidden(true)
    }

    private var text: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.xs) {
            Text(name)
                .textStyle(.titleM)
                .foregroundStyle(Color(.DesignSystem.textPrimary))

            Text(tagline)
                .textStyle(.caption)
                .foregroundStyle(Color(.DesignSystem.textSecondary))

            Text(version)
                .textStyle(.monoS)
                .foregroundStyle(Color(.DesignSystem.textTertiary))
        }
    }
}

// MARK: - Previews

/// Preview only: the header as the design's card `3a` draws it. The screen supplies the real
/// strings; these stand in until it does.
private struct AboutHeaderCatalogue: View {
    var body: some View {
        AboutHeaderView(
            name: "Awake",
            tagline: "Wake on LAN for iPhone",
            version: "2.4.0 (128)"
        )
        .padding(DesignSystem.Spacing.m)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color(.DesignSystem.background))
    }
}

#Preview("Dark") {
    AboutHeaderCatalogue()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    AboutHeaderCatalogue()
        .preferredColorScheme(.light)
}

//
//  AboutScreenView.swift
//  Wake On LAN
//
//  Created by Vladislav Lisianskii on 22. 12. 2026..
//  Copyright © 2026 Vladislav Lisianskii. All rights reserved.
//

import FactoryKit
import SharedProtocolsAndModels
import SwiftUI

struct AboutScreenView: View {

    /// What the donate tile means. The screen does not know the app's navigation — the factory that
    /// builds it does — so it reports the intent and the factory supplies `openDonate()`.
    var onDonate: @MainActor () -> Void = {}

    @Injected(\.bundleInfo)
    private var bundleInfo

    @Injected(\.urlOpener)
    private var urlOpener

    var body: some View {
        ScrollView {
            VStack(alignment: .center, spacing: DesignSystem.Spacing.m) {
                header
                tileGrid
                footer
            }
            .padding(
                EdgeInsets(
                    top: DesignSystem.Spacing.l,
                    leading: DesignSystem.Spacing.m,
                    bottom: DesignSystem.Spacing.l,
                    trailing: DesignSystem.Spacing.m
                )
            )
        }
        // The screen fits on a tall phone and does not on a short one, so the bounce is tied to the
        // content rather than left on: without this it rubber-bands on a screen with nothing to
        // scroll.
        .scrollBounceBehavior(.basedOnSize)
        .background(Color(.DesignSystem.background))
        .navigationTitle(String(localized: .aboutScreenNavigationBarTitle))
        .navigationBarTitleDisplayMode(.inline)
        // `NavigationBarAppearanceAppDelegatePlugin` paints every `UINavigationBar` in
        // `legacyPrimary`, and this screen is pushed into that stack — so it has to say which fill
        // it wants, or it gets the neumorphic grey of the half it is replacing.
        .toolbarBackground(Color(.DesignSystem.background), for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }

    private var header: some View {
        AboutHeaderView(
            name: bundleInfo.displayName,
            tagline: String(localized: .aboutScreenHeaderTagline),
            version: "\(bundleInfo.version) (\(bundleInfo.build))"
        )
    }

    private var tileGrid: some View {
        TileGrid(
            items: AboutMenuItem.allCases,
            columnCount: 2,
            spacing: DesignSystem.Spacing.s
        ) { item in
            tile(for: item)
        }
        // Once, rather than per case: the style descends to every button in the grid, and
        // `ShareLink` takes it too.
        .buttonStyle(.tile)
    }

    /// One tile, in whatever its action needs. Sharing is a `ShareLink` and not a `Button` because
    /// in SwiftUI it is a view that presents the share sheet itself, with no action to hand over.
    @ViewBuilder
    private func tile(for item: AboutMenuItem) -> some View {
        switch item {
        case .rate:
            Button { urlOpener.open(url: AboutLinks.writeReview) } label: { menuTile(for: item) }

        case .sourceCode:
            Button { urlOpener.open(url: AboutLinks.sourceCode) } label: { menuTile(for: item) }

        case .share:
            ShareLink(item: AboutLinks.appStore) { menuTile(for: item) }

        case .donate:
            Button { onDonate() } label: { menuTile(for: item) }
        }
    }

    /// A function rather than a `let` in ``tile(for:)``: a view stored in a local variable makes the
    /// preview's design-time instrumentation ambiguous, and the preview then fails to build while
    /// the app compiles.
    private func menuTile(for item: AboutMenuItem) -> MenuTile {
        MenuTile(configuration: item.tile)
    }

    private var footer: some View {
        AboutFooterView(
            text: String(localized: .aboutScreenFooterPrivacy),
            copyrightText: String(localized: .aboutScreenFooterCopyright)
        )
    }
}

// MARK: - Previews

/// Preview only: a fixed bundle, so the canvas shows the design's version rather than whatever the
/// preview host reports.
private func registerPreviewBundle() {
    Container.shared.bundleInfo.register {
        BundleInfo(
            displayName: "Awake",
            identifier: "com.tr1ckyf0x.wake-on-lan",
            name: "Awake",
            version: "2.4.0",
            build: "128",
            appFonts: nil
        )
    }
}

/// Preview only: the chrome the flow's root puts around a screen, so the canvas draws the
/// navigation bar the app will. The bar is the system's — only its fill and its tint are ours.
private func previewFlow(@ViewBuilder content: () -> some View) -> some View {
    NavigationStack {
        content()
    }
    .tint(Color(.DesignSystem.accentText))
}

#Preview("Dark") {
    registerPreviewBundle()
    return previewFlow {
        AboutScreenView()
    }
    .preferredColorScheme(.dark)
}

#Preview("Light") {
    registerPreviewBundle()
    return previewFlow {
        AboutScreenView()
    }
    .preferredColorScheme(.light)
}

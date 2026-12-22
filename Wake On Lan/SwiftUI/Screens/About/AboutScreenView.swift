//
//  AboutScreenView.swift
//  Wake On LAN
//
//  Created by Vladislav Lisianskii on 22. 12. 2026..
//  Copyright © 2026 Vladislav Lisianskii. All rights reserved.
//

import FactoryKit
import SwiftUI

struct AboutScreenView: View {

    @Injected(\.bundleInfo)
    private var bundleInfo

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
            Button {
                // AW-16 hangs the actions here.
            } label: {
                MenuTile(configuration: item.tile)
            }
            .buttonStyle(.tile)
        }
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
            .toolbarBackground(Color(.DesignSystem.background), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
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

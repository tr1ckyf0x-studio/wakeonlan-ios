//
//  ChooseIconScreenView.swift
//  Wake On LAN
//
//  Created by Vladislav Lisianskii on 26. 12. 2026..
//  Copyright © 2026 Vladislav Lisianskii. All rights reserved.
//

import SwiftUI

/// The icon picker: a tap selects, "Done" hands the selection over.
struct ChooseIconScreenView: View {
    @State private var selectedIcon: HostIcon

    let onCancel: @MainActor () -> Void
    let onDone: @MainActor (HostIcon) -> Void
    let onHeightChange: @MainActor (CGFloat) -> Void

    init(
        selectedIcon: HostIcon,
        onCancel: @escaping @MainActor () -> Void,
        onDone: @escaping @MainActor (HostIcon) -> Void,
        onHeightChange: @escaping @MainActor (CGFloat) -> Void
    ) {
        self.selectedIcon = selectedIcon
        self.onCancel = onCancel
        self.onDone = onDone
        self.onHeightChange = onHeightChange
    }

    var body: some View {
        SheetScreenView(onHeightChange: onHeightChange) {
            grid
        }
        .overlay(alignment: .top) {
            Color(.DesignSystem.hairline)
                .frame(height: DesignSystem.Stroke.thin)
                .padding(.horizontal, DesignSystem.Spacing.m)
        }
        .background(Color(.DesignSystem.surface))
        .toolbarBackground(Color(.DesignSystem.surface), for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { toolbar }
    }

    private var grid: some View {
        TileGrid(items: HostIcon.allCases, columnCount: 5, spacing: DesignSystem.Spacing.xs) { icon in
            Button {
                selectedIcon = icon
            } label: {
                IconTile(symbol: icon.symbol, isSelected: icon == selectedIcon)
            }
            .accessibilityAddTraits(icon == selectedIcon ? .isSelected : [])
        }
        .buttonStyle(.tile)
        .padding(DesignSystem.Spacing.m)
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button(action: onCancel) {
                Text(String(localized: .addHostFormActionSheetCancel))
                    .textStyle(.actionLabelRegular)
                    .foregroundStyle(Color(.DesignSystem.textSecondary))
            }
        }
        .withoutGlass()

        ToolbarItem(placement: .principal) {
            Text(String(localized: .chooseIconScreenTitle))
                .textStyle(.sheetTitle)
                .foregroundStyle(Color(.DesignSystem.textPrimary))
                .accessibilityAddTraits(.isHeader)
        }

        ToolbarItem(placement: .confirmationAction) {
            Button {
                onDone(selectedIcon)
            } label: {
                Text(String(localized: .chooseIconScreenDone))
                    .textStyle(.actionLabel)
                    .foregroundStyle(Color(.DesignSystem.accentText))
            }
        }
        .withoutGlass()
    }
}

// MARK: - Previews

/// Preview only: the screen inside the navigation stack its sheet will give it.
private struct ChooseIconScreenPreview: View {
    var body: some View {
        NavigationStack {
            ChooseIconScreenView(
                selectedIcon: .pc,
                onCancel: { },
                onDone: { _ in },
                onHeightChange: { _ in }
            )
        }
    }
}

#Preview("Dark") {
    ChooseIconScreenPreview()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    ChooseIconScreenPreview()
        .preferredColorScheme(.light)
}

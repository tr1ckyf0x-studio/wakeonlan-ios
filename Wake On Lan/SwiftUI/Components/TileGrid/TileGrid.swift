//
//  TileGrid.swift
//  Wake On LAN
//
//  Created by Vladislav Lisianskii on 7. 12. 2026..
//  Copyright © 2026 Vladislav Lisianskii. All rights reserved.
//

import SwiftUI

/// Items in equal columns. Layout only: a cell that should be pressable is wrapped in a `Button`
/// by the caller, which is what leaves the press style free to differ from cell to cell.
///
/// Generic over the cell: the about menu draws ``MenuTile``, the icon picker square glyphs.
struct TileGrid<Item: Identifiable, Cell: View>: View {
    let items: [Item]
    let columnCount: Int
    /// The gap, on both axes. No default: the menu wants 12 and the picker 8.
    let spacing: CGFloat
    @ViewBuilder let cell: (Item) -> Cell

    /// `spacing` goes here too: `LazyVGrid(spacing:)` sets the row gap alone, and columns
    /// otherwise fall back to 8.
    private var columns: [GridItem] {
        Array(
            repeating: GridItem(.flexible(), spacing: spacing),
            count: columnCount
        )
    }

    var body: some View {
        LazyVGrid(columns: columns, spacing: spacing) {
            ForEach(items) { item in
                cell(item)
            }
        }
    }
}

// MARK: - Previews

/// Preview only: the about screen's four tiles, with its margins, so the columns come out the
/// width the real screen gives them. Items are local — a component must not reach into `Screens/`.
///
/// It wraps each cell in a button because that is how a screen is meant to use the grid, and this
/// is the only place the arrangement is written down.
private struct TileGridCatalogue: View {
    private struct PreviewItem: Identifiable {
        let id: Int
        let configuration: MenuTile.Configuration
    }

    private let items: [PreviewItem] = [
        MenuTile.Configuration(icon: .starFill, style: .plainAccentIcon, title: "Rate the app", subtitle: nil),
        MenuTile.Configuration(icon: .tag, style: .plain, title: "Source code", subtitle: "github.com"),
        MenuTile.Configuration(icon: .squareAndArrowUp, style: .plain, title: "Share", subtitle: nil),
        MenuTile.Configuration(icon: .dollarsign, style: .accent, title: "Support development", subtitle: nil)
    ].enumerated().map { PreviewItem(id: $0.offset, configuration: $0.element) }

    var body: some View {
        TileGrid(items: items, columnCount: 2, spacing: DesignSystem.Spacing.s) { item in
            Button {} label: {
                MenuTile(configuration: item.configuration)
            }
            .buttonStyle(.tile)
        }
        .padding(DesignSystem.Spacing.m)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color(.DesignSystem.background))
    }
}

#Preview("Dark") {
    TileGridCatalogue()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    TileGridCatalogue()
        .preferredColorScheme(.light)
}

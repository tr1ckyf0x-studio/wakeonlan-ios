//
//  IconTile.swift
//  Wake On LAN
//
//  Created by Vladislav Lisianskii on 25. 12. 2026..
//  Copyright © 2026 Vladislav Lisianskii. All rights reserved.
//

import SFSafeSymbols
import SwiftUI

/// One cell of the icon picker: a glyph in a square, filled with the accent when selected.
struct IconTile: View {
    let symbol: SFSymbol
    let isSelected: Bool

    var body: some View {
        Image(systemSymbol: symbol)
            // Some symbols default to hierarchical and tint their screens; the design draws outlines.
            .symbolRenderingMode(.monochrome)
            .font(.system(size: DesignSystem.IconSize.xl, weight: .semibold))
            .foregroundStyle(glyphColor)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(fill, in: shape)
            .overlay {
                shape.strokeBorder(strokeColor, lineWidth: DesignSystem.Stroke.thin)
            }
            .aspectRatio(1, contentMode: .fit)
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: DesignSystem.Radius.m)
    }

    private var fill: Color {
        isSelected ? .DesignSystem.accent : .DesignSystem.chip
    }

    private var glyphColor: Color {
        isSelected ? .DesignSystem.onAccent : .DesignSystem.textSecondary
    }

    private var strokeColor: Color {
        isSelected ? .DesignSystem.accentEdge : .clear
    }
}

// MARK: - Previews

/// Preview only: every host icon in the picker's five columns, with one selected.
private struct IconTileCatalogue: View {
    var body: some View {
        TileGrid(items: HostIcon.allCases, columnCount: 5, spacing: DesignSystem.Spacing.xs) { icon in
            IconTile(symbol: icon.symbol, isSelected: icon == .pc)
        }
        .padding(DesignSystem.Spacing.m)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color(.DesignSystem.surface))
    }
}

#Preview("Dark") {
    IconTileCatalogue()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    IconTileCatalogue()
        .preferredColorScheme(.light)
}

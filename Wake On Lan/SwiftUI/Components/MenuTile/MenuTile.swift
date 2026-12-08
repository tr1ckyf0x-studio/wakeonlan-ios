//
//  MenuTile.swift
//  Wake On LAN
//
//  Created by Vladislav Lisianskii on 7. 12. 2026..
//  Copyright © 2026 Vladislav Lisianskii. All rights reserved.
//

import SFSafeSymbols
import SwiftUI

/// One card of a menu: a glyph above a title, with an optional subtitle, in one of three fills.
///
/// The tile has no height of its own. Its glyph sits at the top and its label at the bottom, and
/// the gap between them is what makes it tall, so a tile is as high as its title is long; the grid
/// that places it equalises its siblings. It draws only — the tap and what it does belong to that
/// grid as well.
struct MenuTile: View {
    private let configuration: Configuration

    private var style: Style { configuration.style }

    init(configuration: Configuration) {
        self.configuration = configuration
    }

    var body: some View {
        VStack(alignment: .leading, spacing: .zero) {
            icon
            Spacer(minLength: DesignSystem.Spacing.xxxl)
            label
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(DesignSystem.Spacing.m)
        .background(style.tileFill, in: shape)
        .overlay {
            shape.strokeBorder(style.strokeColor, lineWidth: DesignSystem.Stroke.thin)
        }
        .shadow(style.shadow)
        // One stop, not two: title and subtitle are separate `Text`s, and VoiceOver would otherwise
        // make the caller swipe between "Source code" and "github.com".
        .accessibilityElement(children: .combine)
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: DesignSystem.Radius.xl)
    }

    /// The chip at the top, with the action's glyph centred in it.
    ///
    /// A fixed square rather than padding: the design draws a 40 pt chip around a 20 pt glyph, and
    /// the 10 pt left on each side is not a step of ``Grid``. The glyph is sized through `.font`
    /// rather than `.resizable()`, which scales the vector's stroke along with its box.
    private var icon: some View {
        Image(systemSymbol: configuration.icon)
            .font(.system(size: DesignSystem.IconSize.l, weight: .semibold))
            .foregroundStyle(style.glyphColor)
            .frame(width: DesignSystem.Size.s, height: DesignSystem.Size.s)
            .background(style.iconChipFillColor, in: .rect(cornerRadius: DesignSystem.Radius.m))
    }

    private var label: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.xxs) {
            Text(configuration.title)
                .textStyle(.actionLabel)
                .foregroundStyle(style.titleColor)

            if let subtitle = configuration.subtitle {
                Text(subtitle)
                    .textStyle(.monoS)
                    .foregroundStyle(style.subtitleColor)
            }
        }
    }
}

extension MenuTile {
    /// Everything a tile draws. One value rather than four parameters, so that a menu can keep its
    /// tiles as data and lay them out in a loop.
    struct Configuration {
        let icon: SFSymbol
        let style: Style
        let title: String
        /// The design draws one only, under "Source code", where it carries the address.
        let subtitle: String?
    }
}

extension MenuTile {
    /// How a menu tile is filled. The design draws three, and no others are expressible on
    /// purpose: an accent tile always carries an accent glyph.
    enum Style {
        /// A `surface` fill behind a hairline outline, with a neutral chip and a secondary glyph.
        case plain

        /// The accent fill, with a shadow beneath it and no outline. Design-system rule 1 allows
        /// one accent per screen, so at most one tile in a menu may carry it.
        case accent

        /// `plain`, with the glyph and its chip drawn in the accent: the leading action of an
        /// otherwise neutral row.
        case plainAccentIcon

        fileprivate var tileFill: Color {
            switch self {
            case .plain, .plainAccentIcon: .DesignSystem.surface
            case .accent: .DesignSystem.accent
            }
        }

        /// `.clear` rather than an optional: a tile that draws no outline still has the overlay, so
        /// that moving between styles does not change the view's identity.
        fileprivate var strokeColor: Color {
            switch self {
            case .plain, .plainAccentIcon: .DesignSystem.hairline
            case .accent: .clear
            }
        }

        fileprivate var iconChipFillColor: Color {
            switch self {
            case .plain: .DesignSystem.chip
            case .accent: .DesignSystem.chipOnAccent
            case .plainAccentIcon: .DesignSystem.chipAccent
            }
        }

        /// `accentText` rather than `accent` for the glyph: the accent is a fill colour, and as a
        /// foreground on the light theme it measures 1.4 : 1, which the audit in section 08 of the
        /// design rejected. `AccentText` is the darkened variant that audit produced.
        fileprivate var glyphColor: Color {
            switch self {
            case .plain: .DesignSystem.textSecondary
            case .accent: .DesignSystem.onAccent
            case .plainAccentIcon: .DesignSystem.accentText
            }
        }

        fileprivate var titleColor: Color {
            switch self {
            case .plain, .plainAccentIcon: .DesignSystem.textPrimary
            case .accent: .DesignSystem.onAccent
            }
        }

        /// The design draws a subtitle on one tile only, and that tile is ``plain``. On an accent
        /// fill the tertiary grey would be illegible, so the accent case falls back to the colour
        /// its title uses.
        fileprivate var subtitleColor: Color {
            switch self {
            case .plain, .plainAccentIcon: .DesignSystem.textTertiary
            case .accent: .DesignSystem.onAccent
            }
        }

        fileprivate var shadow: DesignSystem.Shadow {
            switch self {
            case .plain, .plainAccentIcon: .hidden
            case .accent: .accent
            }
        }
    }
}

// MARK: - Previews

/// Preview only: the four tiles of the about screen, laid out as the design draws them.
///
/// The tiles split whatever width the canvas offers rather than being pinned to the device's
/// column, because the tile does not care how wide it is. Equal row heights are the grid's job,
/// not the tile's, so the catalogue asks for them the same way the screen will.
private struct MenuTileCatalogue: View {
    private let tiles: [MenuTile.Configuration] = [
        .init(icon: .starFill, style: .plainAccentIcon, title: "Rate the app", subtitle: nil),
        .init(icon: .tag, style: .plain, title: "Source code", subtitle: "github.com"),
        .init(icon: .squareAndArrowUp, style: .plain, title: "Share", subtitle: nil),
        .init(icon: .dollarsign, style: .accent, title: "Support development", subtitle: nil)
    ]

    var body: some View {
        VStack(spacing: DesignSystem.Spacing.s) {
            row(tiles[0], tiles[1])
            row(tiles[2], tiles[3])
        }
        .padding(DesignSystem.Spacing.m)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color(.DesignSystem.background))
    }

    private func row(
        _ leading: MenuTile.Configuration,
        _ trailing: MenuTile.Configuration
    ) -> some View {
        HStack(alignment: .top, spacing: DesignSystem.Spacing.s) {
            MenuTile(configuration: leading)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            MenuTile(configuration: trailing)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

#Preview("Dark") {
    MenuTileCatalogue()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    MenuTileCatalogue()
        .preferredColorScheme(.light)
}

//
//  ButtonStyles.swift
//  Wake on LAN
//

import SFSafeSymbols
import SwiftUI

/// The screen's single main action, from the buttons block of design-system section 05.
///
/// Full width, 56 tall, accent fill, and a soft accent shadow beneath it. On the light theme it also
/// takes a 1 pt edge: the accent against `background` measures 1.41 : 1 there, so without the edge
/// the button has no discernible boundary. `AccentEdge` is that colour on light and fully
/// transparent on dark, where the fill already reaches 12.63 : 1 on its own — which keeps the theme
/// decision in the asset catalogue instead of in this view.
///
/// Design-system rule 1 allows one accent per screen, so there should be at most one of these
/// visible at a time.
struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .labelStyle(ButtonLabelStyle(glyphSize: DesignSystem.IconSize.m))
            .textStyle(.navTitle)
            .foregroundStyle(Color(.DesignSystem.onAccent))
            .frame(maxWidth: .infinity)
            .frame(height: DesignSystem.Size.l)
            .background(Color(.DesignSystem.accent), in: .rect(cornerRadius: DesignSystem.Radius.l))
            .overlay {
                RoundedRectangle(cornerRadius: DesignSystem.Radius.l)
                    .strokeBorder(Color(.DesignSystem.accentEdge), lineWidth: DesignSystem.Stroke.thin)
            }
            .shadow(.accent)
            .opacity(configuration.isPressed ? pressedOpacity : 1)
    }
}

/// The small buttons that sit in a row — a paywall's "Buy", a failed row's "Again".
struct CompactButtonStyle: ButtonStyle {
    enum Emphasis {
        /// Accent fill — an affirmative action inside a card.
        case accent
        /// Chip fill — the neutral alternative next to an accent one.
        case secondary
        /// No fill, accent text — a repeat or a retry.
        case plain
    }

    let emphasis: Emphasis

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .labelStyle(ButtonLabelStyle(glyphSize: DesignSystem.IconSize.s))
            .textStyle(.actionLabelCompact)
            .foregroundStyle(foreground)
            .padding(.vertical, DesignSystem.Spacing.xs)
            .padding(.horizontal, DesignSystem.Spacing.m)
            .background(background, in: .rect(cornerRadius: DesignSystem.Radius.l))
            .opacity(configuration.isPressed ? pressedOpacity : 1)
    }

    private var foreground: Color {
        switch emphasis {
        case .accent: Color(.DesignSystem.onAccent)
        case .secondary: Color(.DesignSystem.textPrimary)
        case .plain: Color(.DesignSystem.accentText)
        }
    }

    private var background: Color {
        switch emphasis {
        case .accent: Color(.DesignSystem.accent)
        case .secondary: Color(.DesignSystem.chip)
        case .plain: .clear
        }
    }
}

/// A whole tile as a button: the cell draws itself, this only answers the finger.
struct TileButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? pressedOpacity : 1)
    }
}

// MARK: - Pressed state

/// Not a design token: the design specifies no pressed state at all, so this is not a value taken
/// from it. A button with no feedback reads as broken, and this is the smallest thing that answers
/// the tap — invented here, so it lives here rather than in the design system.
private let pressedOpacity: Double = 0.85

// MARK: - Label

/// Lays a `Label` out the way the design draws a button's contents: the glyph at a fixed size, then
/// the design's gap, then the title. Without it `Label` picks its own spacing from the font.
private struct ButtonLabelStyle: LabelStyle {
    let glyphSize: CGFloat

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: DesignSystem.Spacing.s) {
            configuration.icon
                .font(.system(size: glyphSize, weight: .semibold))
            configuration.title
        }
    }
}

// MARK: - ButtonStyle

extension ButtonStyle where Self == PrimaryButtonStyle {
    /// The screen's single main action: full width, 56 tall, accent.
    static var primary: Self { PrimaryButtonStyle() }
}

extension ButtonStyle where Self == TileButtonStyle {
    /// A whole tile in a ``TileGrid``.
    static var tile: Self { TileButtonStyle() }
}

extension ButtonStyle where Self == CompactButtonStyle {
    /// A small button in a row. See ``CompactButtonStyle/Emphasis`` for which fill to use.
    static func compact(_ emphasis: CompactButtonStyle.Emphasis) -> Self {
        CompactButtonStyle(emphasis: emphasis)
    }
}

// MARK: - Previews

private struct ButtonCatalogue: View {
    var body: some View {
        VStack(spacing: DesignSystem.Spacing.s) {
            Button {
            } label: {
                Label("Add host", systemSymbol: .plus)
            }
            .buttonStyle(.primary)

            HStack(spacing: DesignSystem.Spacing.s) {
                Button("Buy") {}
                    .buttonStyle(.compact(.accent))
                Button("Buy") {}
                    .buttonStyle(.compact(.secondary))
                Button("Again") {}
                    .buttonStyle(.compact(.plain))
                Spacer()
            }

            // Half width, like a column of the two-column menu — catalogue chrome, so a literal is
            // allowed. `fixedSize` vertically because the tile ends in a greedy `Spacer` and would
            // otherwise eat the whole catalogue; in a grid the row is what bounds it.
            HStack(spacing: DesignSystem.Spacing.s) {
                Button {
                } label: {
                    MenuTile(
                        configuration: .init(icon: .starFill, style: .plainAccentIcon, title: "Tile", subtitle: nil)
                    )
                }
                .buttonStyle(.tile)
                .frame(width: 180)
                .fixedSize(horizontal: false, vertical: true)
                Spacer()
            }
        }
        .padding(DesignSystem.Spacing.m)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color(.DesignSystem.background))
    }
}

#Preview("Dark") {
    ButtonCatalogue()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    ButtonCatalogue()
        .preferredColorScheme(.light)
}

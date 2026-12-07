//
//  DesignSystemCatalogue.swift
//  Wake on LAN
//

import SwiftUI

/// Preview-only specimen of the whole design system: palette, type, radii, spacing, strokes and
/// shadows, in both themes.
///
/// This is the library made visible. The values themselves live in ``Grid``, ``Radius``,
/// ``Spacing``, ``Size``, ``Stroke``, ``TextStyle``, ``Shadow`` and ``Motion``, and the colours in
/// `Colors.xcassets/DesignSystem`; this file only draws them, so that "what does this app have?"
/// is answered by looking rather than by reading eight files.
///
/// The colour list is written out by hand because generated asset symbols cannot be enumerated. A
/// colour added to the catalogue and not to this list simply does not appear here — which is the
/// cheapest reminder there is.
private struct DesignSystemCatalogue: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.groupToNextSection) {
                section("Palette") { palette }
                section("Type") { type }
                section("Radius") { radii }
                section("Spacing") { spacing }
                section("Stroke") { strokes }
                section("Shadow") { shadows }
            }
            .padding(Spacing.screenMargin)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Color(.DesignSystem.background))
    }

    // MARK: - Palette

    private var palette: some View {
        VStack(alignment: .leading, spacing: Spacing.titleToSubtitle) {
            ForEach(Self.colours, id: \.name) { swatch in
                HStack(spacing: Spacing.betweenCards) {
                    RoundedRectangle(cornerRadius: Radius.key)
                        .fill(swatch.colour)
                        .frame(width: Size.menuTileChip, height: Size.listRowSingleLine / 2)
                        .overlay {
                            RoundedRectangle(cornerRadius: Radius.key)
                                .strokeBorder(Color(.DesignSystem.hairline), lineWidth: Stroke.hairline)
                        }
                    Text(swatch.name)
                        .textStyle(.monoS)
                        .foregroundStyle(Color(.DesignSystem.textSecondary))
                }
            }
        }
    }

    // MARK: - Type

    private var type: some View {
        VStack(alignment: .leading, spacing: Spacing.sectionHeaderToGroup) {
            ForEach(TextStyle.allCases, id: \.self) { style in
                VStack(alignment: .leading, spacing: Spacing.titleToSubtitle) {
                    Text(String(describing: style))
                        .textStyle(.monoS)
                        .foregroundStyle(Color(.DesignSystem.textTertiary))
                    Text(Self.sample(for: style))
                        .textStyle(style)
                        .foregroundStyle(Color(.DesignSystem.textPrimary))
                }
            }
        }
    }

    // MARK: - Geometry

    private var radii: some View {
        HStack(alignment: .bottom, spacing: Spacing.betweenCards) {
            specimen("key", Radius.key)
            specimen("tile", Radius.tile)
            specimen("group", Radius.group)
            specimen("card", Radius.card)
            specimen("iconXL", Radius.iconXL)
        }
    }

    private func specimen(_ name: String, _ radius: CGFloat) -> some View {
        VStack(spacing: Spacing.titleToSubtitle) {
            RoundedRectangle(cornerRadius: radius)
                .fill(Color(.DesignSystem.surface))
                .frame(width: Size.listRowSingleLine, height: Size.listRowSingleLine)
                .overlay {
                    RoundedRectangle(cornerRadius: radius)
                        .strokeBorder(Color(.DesignSystem.accent), lineWidth: Stroke.hairline)
                }
            Text("\(name) · \(Int(radius))")
                .textStyle(.monoS)
                .foregroundStyle(Color(.DesignSystem.textTertiary))
        }
    }

    private var spacing: some View {
        VStack(alignment: .leading, spacing: Spacing.titleToSubtitle) {
            ForEach(1...6, id: \.self) { step in
                HStack(spacing: Spacing.betweenCards) {
                    Rectangle()
                        .fill(Color(.DesignSystem.accent))
                        .frame(width: Grid.x(step), height: Grid.x(3))
                    Text("x\(step) · \(Int(Grid.x(step)))")
                        .textStyle(.monoS)
                        .foregroundStyle(Color(.DesignSystem.textSecondary))
                }
            }
        }
    }

    private var strokes: some View {
        VStack(alignment: .leading, spacing: Spacing.betweenCards) {
            weight("hairline · 1", Stroke.hairline)
            weight("statusRingPolling · 2", Stroke.statusRingPolling)
        }
    }

    private func weight(_ name: String, _ width: CGFloat) -> some View {
        HStack(spacing: Spacing.betweenCards) {
            Circle()
                .strokeBorder(Color(.DesignSystem.textPrimary), lineWidth: width)
                .frame(width: Size.deviceIcon, height: Size.deviceIcon)
            Text(name)
                .textStyle(.monoS)
                .foregroundStyle(Color(.DesignSystem.textSecondary))
        }
    }

    private var shadows: some View {
        HStack(spacing: Spacing.groupToNextSection) {
            drop("accent", .accent)
            drop("sheet", .sheet)
        }
    }

    private func drop(_ name: String, _ shadow: Shadow) -> some View {
        VStack(spacing: Spacing.sectionHeaderToGroup) {
            RoundedRectangle(cornerRadius: Radius.group)
                .fill(Color(.DesignSystem.accent))
                .frame(width: Size.listRowSingleLine, height: Size.listRowSingleLine)
                .shadow(shadow)
            Text(name)
                .textStyle(.monoS)
                .foregroundStyle(Color(.DesignSystem.textTertiary))
        }
    }

    // MARK: - Chrome

    private func section(
        _ title: String,
        @ViewBuilder content: () -> some View
    ) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sectionHeaderToGroup) {
            Text(title)
                .textStyle(.overline)
                .foregroundStyle(Color(.DesignSystem.textTertiary))
            content()
        }
    }
}

// MARK: - Contents

extension DesignSystemCatalogue {
    fileprivate struct Swatch {
        let name: String
        let colour: Color
    }

    fileprivate static let colours: [Swatch] = [
        Swatch(name: "accent", colour: Color(.DesignSystem.accent)),
        Swatch(name: "accentEdge", colour: Color(.DesignSystem.accentEdge)),
        Swatch(name: "accentText", colour: Color(.DesignSystem.accentText)),
        Swatch(name: "onAccent", colour: Color(.DesignSystem.onAccent)),
        Swatch(name: "background", colour: Color(.DesignSystem.background)),
        Swatch(name: "surface", colour: Color(.DesignSystem.surface)),
        Swatch(name: "chip", colour: Color(.DesignSystem.chip)),
        Swatch(name: "chipAccent", colour: Color(.DesignSystem.chipAccent)),
        Swatch(name: "chipOnAccent", colour: Color(.DesignSystem.chipOnAccent)),
        Swatch(name: "hairline", colour: Color(.DesignSystem.hairline)),
        Swatch(name: "stroke", colour: Color(.DesignSystem.stroke)),
        Swatch(name: "textPrimary", colour: Color(.DesignSystem.textPrimary)),
        Swatch(name: "textSecondary", colour: Color(.DesignSystem.textSecondary)),
        Swatch(name: "textTertiary", colour: Color(.DesignSystem.textTertiary)),
        Swatch(name: "statusOn", colour: Color(.DesignSystem.statusOn)),
        Swatch(name: "statusQuiet", colour: Color(.DesignSystem.statusQuiet)),
        Swatch(name: "statusGlow", colour: Color(.DesignSystem.statusGlow)),
        Swatch(name: "warning", colour: Color(.DesignSystem.warning)),
        Swatch(name: "warningText", colour: Color(.DesignSystem.warningText)),
        Swatch(name: "keyboard", colour: Color(.DesignSystem.keyboard)),
        Swatch(name: "keyboardKey", colour: Color(.DesignSystem.keyboardKey)),
        Swatch(name: "shadowAccent", colour: Color(.DesignSystem.shadowAccent)),
        Swatch(name: "shadowSheet", colour: Color(.DesignSystem.shadowSheet))
    ]

    /// Text that shows what each style is for, in the words the design uses.
    fileprivate static func sample(for style: TextStyle) -> String {
        switch style {
        case .titleL: "Thank you for using"
        case .titleM: "Awake"
        case .titleS: "499 ₽"
        case .navTitle: "New host"
        case .actionLabel: "Done"
        case .fieldValue: "Gaming PC"
        case .fieldValueMono: "FF:AA:11:FD:FF:FF"
        case .fieldLabel: "MAC address"
        case .rowTitle: "Home server"
        case .chipLabel: "Office"
        case .chipLabelSelected: "Home"
        case .buttonCompact: "Again"
        case .caption: "A small thank you"
        case .hint: "Your computer's MAC address. You can find it in the Ethernet network settings."
        case .overline: "Home · 3"
        case .monoS: "09:41 · Gaming PC · sent"
        case .badge: "Most chosen"
        }
    }
}

// MARK: - Previews

#Preview("Dark") {
    DesignSystemCatalogue()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    DesignSystemCatalogue()
        .preferredColorScheme(.light)
}

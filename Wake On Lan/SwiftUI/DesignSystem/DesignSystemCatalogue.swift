//
//  DesignSystemCatalogue.swift
//  Wake on LAN
//

import SFSafeSymbols
import SwiftUI

/// Preview only, the whole design system: palette, type, radii, spacing, strokes, shadows and
/// gradients, in both themes.
///
/// This is the library made visible. The values themselves live in ``Grid``, ``Radius``,
/// ``Spacing``, ``Size``, ``Stroke``, ``TextStyle``, ``Shadow``, ``Gradient`` and ``Motion``, and
/// the colours in
/// `Colors.xcassets/DesignSystem`; this file only draws them, so that "what does this app have?"
/// is answered by looking rather than by reading eight files.
///
/// The colour list is written out by hand because generated asset symbols cannot be enumerated. A
/// colour added to the catalogue and not to this list simply does not appear here — which is the
/// cheapest reminder there is.
private struct DesignSystemCatalogue: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spacing.l) {
                section("Palette") { palette }
                section("Type") { type }
                section("Radius") { radii }
                section("Spacing") { spacing }
                section("Icon size") { glyphs }
                section("Size") { boxes }
                section("Stroke") { strokes }
                section("Shadow") { shadows }
                section("Gradient") { gradients }
            }
            .padding(DesignSystem.Spacing.m)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Color(.DesignSystem.background))
    }

    // MARK: - Palette

    private var palette: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.xxs) {
            ForEach(Self.colours, id: \.name) { swatch in
                HStack(spacing: DesignSystem.Spacing.s) {
                    RoundedRectangle(cornerRadius: DesignSystem.Radius.s)
                        .fill(swatch.colour)
                        .frame(width: DesignSystem.Size.s, height: DesignSystem.Size.l / 2)
                        .overlay {
                            RoundedRectangle(cornerRadius: DesignSystem.Radius.s)
                                .strokeBorder(Color(.DesignSystem.hairline), lineWidth: DesignSystem.Stroke.thin)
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
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.xs) {
            ForEach(DesignSystem.TextStyle.allCases, id: \.self) { style in
                VStack(alignment: .leading, spacing: DesignSystem.Spacing.xxs) {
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
        HStack(alignment: .bottom, spacing: DesignSystem.Spacing.s) {
            radiusBox("s", DesignSystem.Radius.s)
            radiusBox("m", DesignSystem.Radius.m)
            radiusBox("l", DesignSystem.Radius.l)
            radiusBox("xl", DesignSystem.Radius.xl)
            radiusBox("xxl", DesignSystem.Radius.xxl)
        }
    }

    private func radiusBox(_ name: String, _ radius: CGFloat) -> some View {
        VStack(spacing: DesignSystem.Spacing.xxs) {
            RoundedRectangle(cornerRadius: radius)
                .fill(Color(.DesignSystem.surface))
                .frame(width: DesignSystem.Size.l, height: DesignSystem.Size.l)
                .overlay {
                    RoundedRectangle(cornerRadius: radius)
                        .strokeBorder(Color(.DesignSystem.accent), lineWidth: DesignSystem.Stroke.thin)
                }
            Text(verbatim: "\(name) · \(Int(radius))")
                .textStyle(.monoS)
                .foregroundStyle(Color(.DesignSystem.textTertiary))
        }
    }

    private var spacing: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.xxs) {
            ForEach(Self.spacingSteps, id: \.name) { step in
                HStack(spacing: DesignSystem.Spacing.s) {
                    Rectangle()
                        .fill(Color(.DesignSystem.accent))
                        .frame(width: step.value, height: DesignSystem.Spacing.s)
                    Text(verbatim: "\(step.name) · \(Int(step.value))")
                        .textStyle(.monoS)
                        .foregroundStyle(Color(.DesignSystem.textSecondary))
                }
            }
        }
    }

    private var glyphs: some View {
        HStack(alignment: .bottom, spacing: DesignSystem.Spacing.xl) {
            glyph("s", DesignSystem.IconSize.s)
            glyph("m", DesignSystem.IconSize.m)
            glyph("l", DesignSystem.IconSize.l)
            glyph("xl", DesignSystem.IconSize.xl)
            glyph("xxl", DesignSystem.IconSize.xxl)
        }
    }

    private func glyph(_ name: String, _ size: CGFloat) -> some View {
        VStack(spacing: DesignSystem.Spacing.xxs) {
            Image(systemSymbol: .starFill)
                .font(.system(size: size, weight: .semibold))
                .foregroundStyle(Color(.DesignSystem.accent))
                .frame(height: DesignSystem.IconSize.xxl, alignment: .bottom)
            Text(verbatim: "\(name) · \(Int(size))")
                .textStyle(.monoS)
                .fixedSize()
                .foregroundStyle(Color(.DesignSystem.textTertiary))
        }
    }

    private var boxes: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.s) {
            HStack(alignment: .bottom, spacing: DesignSystem.Spacing.s) {
                box("xxs", DesignSystem.Size.xxs)
                box("xs", DesignSystem.Size.xs)
                box("s", DesignSystem.Size.s)
                box("m", DesignSystem.Size.m)
                box("l", DesignSystem.Size.l)
            }
            HStack(alignment: .bottom, spacing: DesignSystem.Spacing.s) {
                box("xl", DesignSystem.Size.xl)
                box("xxl", DesignSystem.Size.xxl)
            }
        }
    }

    private func box(_ name: String, _ side: CGFloat) -> some View {
        VStack(spacing: DesignSystem.Spacing.xxs) {
            RoundedRectangle(cornerRadius: DesignSystem.Radius.m)
                .fill(Color(.DesignSystem.chip))
                .frame(width: side, height: side)
            Text(verbatim: "\(name) · \(Int(side))")
                .textStyle(.monoS)
                .foregroundStyle(Color(.DesignSystem.textTertiary))
        }
    }

    private var strokes: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.s) {
            weight("thin · 1", DesignSystem.Stroke.thin)
            weight("thick · 2", DesignSystem.Stroke.thick)
        }
    }

    private func weight(_ name: String, _ width: CGFloat) -> some View {
        HStack(spacing: DesignSystem.Spacing.s) {
            Circle()
                .strokeBorder(Color(.DesignSystem.textPrimary), lineWidth: width)
                .frame(width: DesignSystem.IconSize.l, height: DesignSystem.IconSize.l)
            Text(name)
                .textStyle(.monoS)
                .foregroundStyle(Color(.DesignSystem.textSecondary))
        }
    }

    private var shadows: some View {
        HStack(spacing: DesignSystem.Spacing.l) {
            drop("accent", .accent)
            drop("sheet", .sheet)
        }
    }

    // MARK: - Gradient

    private var gradients: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.xs) {
            RoundedRectangle(cornerRadius: DesignSystem.Radius.xl)
                .fill(Color(.DesignSystem.surface))
                .overlay {
                    RoundedRectangle(cornerRadius: DesignSystem.Radius.xl)
                        .fill(DesignSystem.Gradient.aboutHeader)
                }
                .frame(height: DesignSystem.Size.xl + DesignSystem.Spacing.m * 2)
            Text(verbatim: "aboutHeader")
                .textStyle(.monoS)
                .foregroundStyle(Color(.DesignSystem.textTertiary))
        }
    }

    // MARK: - Shadow helpers

    private func drop(_ name: String, _ shadow: DesignSystem.Shadow) -> some View {
        VStack(spacing: DesignSystem.Spacing.xs) {
            RoundedRectangle(cornerRadius: DesignSystem.Radius.l)
                .fill(Color(.DesignSystem.accent))
                .frame(width: DesignSystem.Size.l, height: DesignSystem.Size.l)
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
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.xs) {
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

    fileprivate struct Step {
        let name: String
        let value: CGFloat
    }

    fileprivate static let spacingSteps: [Step] = [
        Step(name: "xxs", value: DesignSystem.Spacing.xxs),
        Step(name: "xs", value: DesignSystem.Spacing.xs),
        Step(name: "s", value: DesignSystem.Spacing.s),
        Step(name: "m", value: DesignSystem.Spacing.m),
        Step(name: "l", value: DesignSystem.Spacing.l),
        Step(name: "xl", value: DesignSystem.Spacing.xl),
        Step(name: "xxl", value: DesignSystem.Spacing.xxl),
        Step(name: "xxxl", value: DesignSystem.Spacing.xxxl)
    ]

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
        Swatch(name: "gradientAccent", colour: Color(.DesignSystem.gradientAccent)),
        Swatch(name: "focusAccent", colour: Color(.DesignSystem.focusAccent)),
        Swatch(name: "noteAccent", colour: Color(.DesignSystem.noteAccent)),
        Swatch(name: "noteStrokeAccent", colour: Color(.DesignSystem.noteStrokeAccent)),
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
    fileprivate static func sample(for style: DesignSystem.TextStyle) -> String {
        switch style {
        case .titleL: "Thank you for using"
        case .titleM: "Awake"
        case .titleS: "499 ₽"
        case .navTitle: "New host"
        case .sheetTitle: "Icon"
        case .actionLabel: "Done"
        case .actionLabelRegular: "Cancel"
        case .fieldValue: "Gaming PC"
        case .fieldValueMono: "FF:AA:11:FD:FF:FF"
        case .fieldValueMonoCompact: "255.255.255.255"
        case .fieldLabel: "MAC address"
        case .rowTitle: "Home server"
        case .chipLabel: "Office"
        case .chipLabelSelected: "Home"
        case .actionLabelCompact: "Again"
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

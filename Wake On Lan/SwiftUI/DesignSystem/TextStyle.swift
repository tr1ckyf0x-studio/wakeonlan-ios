//
//  TextStyle.swift
//  Wake on LAN
//

import SwiftUI
import UIKit

extension DesignSystem {
    /// The type scale of section 02 — the app's font library.
    ///
    /// Apply with ``SwiftUI/View/textStyle(_:)``, never a bare `.font`, which drops the tracking.
    /// **Not on ``Grid``**: type has its own steps. A line height appears only where it does
    /// something, and tracking only ever widens; the design document says why.
    enum TextStyle: Hashable, CaseIterable {
        /// 30 · 700
        case titleL
        /// 24 · 700
        case titleM
        /// 22 · 700
        case titleS
        /// 17 · 600 — navigation bar title
        case navTitle
        /// 15 · 600 · +0.2 · caps — a sheet's title
        case sheetTitle
        /// 16 · 600 — a menu tile's title.
        case actionLabel
        /// 16 · 400 — the quieter action beside an ``actionLabel``, such as "Cancel"
        case actionLabelRegular
        /// 17 · 400 — a value inside a form field
        case fieldValue
        /// 17 · 400 · +0.5 · monospaced — an address inside a form field
        case fieldValueMono
        /// 15 · 400 · monospaced — an address or a port in a field that shares its row
        case fieldValueMonoCompact
        /// 11 · 600 · +0.8 · caps — the label inside a form field
        case fieldLabel
        /// 16 · 500 — a host name in a list row
        case rowTitle
        /// 14 · 500 · radius 13 chip
        case chipLabel
        /// 14 · 600 — the selected chip
        case chipLabelSelected
        /// 13 · 600 — the label of a compact button
        case actionLabelCompact
        /// 13 / 1.4 · 400
        case caption
        /// 12 / 1.45 · 400 — the explanation under a field
        case hint
        /// 11 · 600 · +1.3 · caps — a section heading
        case overline
        /// 11 / 1.3 · 400 · +0.3 · monospaced — addresses and the log
        case monoS
        /// 10 · 600 · +0.5 · caps — on an accent fill
        case badge
    }
}

// MARK: - View

extension View {
    /// Applies a design-system text style: font, tracking, line height and letter case at once.
    func textStyle(_ style: DesignSystem.TextStyle) -> some View {
        modifier(TextStyleModifier(style: style))
    }
}

private struct TextStyleModifier: ViewModifier {
    let style: DesignSystem.TextStyle

    func body(content: Content) -> some View {
        let metrics = DesignSystem.TextStyle.Metrics(style: style)

        content
            .font(metrics.font)
            .tracking(metrics.tracking)
            .lineSpacing(metrics.lineSpacing)
            .textCase(metrics.isUppercased ? .uppercase : nil)
    }
}

// MARK: - Metrics

extension DesignSystem.TextStyle {
    /// One row of the type scale, in the design's own terms.
    fileprivate struct Metrics {
        var size: CGFloat
        var weight: Font.Weight = .regular
        var isMonospaced = false

        /// A multiple of the size, the way the design writes it (`13 / 1.4`). Styles the design
        /// gives no ratio for, and styles whose ratio falls below the font's own line box, stay
        /// at 1.
        var lineHeight: CGFloat = 1
        var tracking: CGFloat = 0
        var isUppercased = false
    }
}

// The mapping lives in its own extension so that `Metrics` keeps its memberwise initialiser, which
// every case below delegates to.
extension DesignSystem.TextStyle.Metrics {
    var font: Font {
        isMonospaced
            ? .system(size: size, weight: weight, design: .monospaced)
            : .system(size: size, weight: weight)
    }

    /// SwiftUI's `lineSpacing` is the gap *added between* lines, while the design writes line height
    /// as a multiple of the size. The gap is therefore the difference between the two, and the font's
    /// own line height — which is already taller than its point size — has to be measured rather
    /// than assumed.
    var lineSpacing: CGFloat {
        guard lineHeight > 1 else { return 0 }

        let uiWeight = UIFont.Weight(rawValue: weight.uiKitRawValue)
        let natural = isMonospaced
            ? UIFont.monospacedSystemFont(ofSize: size, weight: uiWeight).lineHeight
            : UIFont.systemFont(ofSize: size, weight: uiWeight).lineHeight

        return max(0, size * lineHeight - natural)
    }

    init(style: DesignSystem.TextStyle) {
        switch style {
        case .titleL:
            self.init(size: 30, weight: .bold)

        case .titleM:
            self.init(size: 24, weight: .bold)

        case .titleS:
            self.init(size: 22, weight: .bold)

        case .navTitle:
            self.init(size: 17, weight: .semibold)

        case .sheetTitle:
            self.init(size: 15, weight: .semibold, tracking: 0.2, isUppercased: true)

        case .actionLabel:
            self.init(size: 16, weight: .semibold)

        case .actionLabelRegular:
            self.init(size: 16)

        case .fieldValue:
            self.init(size: 17)

        case .fieldValueMono:
            self.init(size: 17, isMonospaced: true, tracking: 0.5)

        case .fieldValueMonoCompact:
            self.init(size: 15, isMonospaced: true)

        case .fieldLabel:
            self.init(size: 11, weight: .semibold, tracking: 0.8, isUppercased: true)

        case .rowTitle:
            self.init(size: 16, weight: .medium)

        case .chipLabel:
            self.init(size: 14, weight: .medium)

        case .chipLabelSelected:
            self.init(size: 14, weight: .semibold)

        case .actionLabelCompact:
            self.init(size: 13, weight: .semibold)

        case .caption:
            self.init(size: 13, lineHeight: 1.4)

        case .hint:
            self.init(size: 12, lineHeight: 1.45)

        case .overline:
            self.init(size: 11, weight: .semibold, tracking: 1.3, isUppercased: true)

        case .monoS:
            self.init(size: 11, isMonospaced: true, lineHeight: 1.3, tracking: 0.3)

        case .badge:
            self.init(size: 10, weight: .semibold, tracking: 0.5, isUppercased: true)
        }
    }
}

// `Font.Weight` carries no way to reach the matching `UIFont.Weight`, and the two are the same set
// of values, so the bridge is written out once here rather than at every measurement.
private extension Font.Weight {
    var uiKitRawValue: CGFloat {
        switch self {
        case .ultraLight: UIFont.Weight.ultraLight.rawValue
        case .thin: UIFont.Weight.thin.rawValue
        case .light: UIFont.Weight.light.rawValue
        case .medium: UIFont.Weight.medium.rawValue
        case .semibold: UIFont.Weight.semibold.rawValue
        case .bold: UIFont.Weight.bold.rawValue
        case .heavy: UIFont.Weight.heavy.rawValue
        case .black: UIFont.Weight.black.rawValue
        default: UIFont.Weight.regular.rawValue
        }
    }
}

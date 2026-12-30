//
//  SwiftUIFlowRootView.swift
//  Wake on LAN
//

import SFSafeSymbols
import SwiftUI

/// The root of the SwiftUI flow while that flow is still being built.
///
/// Temporary scaffolding: it exists so the flag has something to show and so the design-system
/// components can be judged on a device rather than in a preview canvas. Every screen replaces a
/// part of it, and it is gone once the host list lands.
struct SwiftUIFlowRootView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DesignSystem.Spacing.l) {
                    section("Host status") {
                        VStack(alignment: .leading, spacing: DesignSystem.Spacing.s) {
                            ForEach(HostStatus.allCases, id: \.self) { status in
                                HStack(spacing: DesignSystem.Spacing.s) {
                                    HostStatusIndicator(status: status)
                                        .frame(width: DesignSystem.Size.xxs, height: DesignSystem.Size.xxs)
                                    Text(status.name)
                                        .textStyle(.rowTitle)
                                        .foregroundStyle(Color(.DesignSystem.textPrimary))
                                }
                            }
                        }
                    }

                    section("Buttons") {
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
                        }
                    }
                }
                .padding(DesignSystem.Spacing.m)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(Color(.DesignSystem.background))
            .navigationTitle("SwiftUI flow")
        }
    }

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

#Preview("Dark") {
    SwiftUIFlowRootView()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    SwiftUIFlowRootView()
        .preferredColorScheme(.light)
}

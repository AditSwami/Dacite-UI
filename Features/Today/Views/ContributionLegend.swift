//
//  ContributionLegend.swift
//  Dacite-UI
//
//  The "Less ▢▢▢▢▢ More" key under the heat map card.
//

import SwiftUI

struct ContributionLegend: View {
    var body: some View {
        HStack(spacing: 4) {
            Text("Less")
            ForEach(0..<5, id: \.self) { HeatCell(level: $0) }
            Text("More")
        }
        .font(.caption)
        .foregroundStyle(Theme.textSecondary)
        .frame(maxWidth: .infinity, alignment: .trailing)
        .accessibilityHidden(true)
    }
}

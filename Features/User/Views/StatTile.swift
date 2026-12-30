//
//  StatTile.swift
//  Dacite-UI
//
//  One number with a label under it, on a card. UserStatsRow lines them up.
//

import SwiftUI

struct StatTile: View {
    /// Nil until it has loaded.
    let value: Int?
    let label: String
    /// What the value is out of, shown as "2/3".
    var total: Int? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            number
                .font(.title.bold())
                .monospacedDigit()
                .foregroundStyle(Theme.textPrimary)
                .contentTransition(.numericText())
                .accessibilityLabel(spokenValue)
            Text(label)
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(16)
        .background(Theme.surface, in: .rect(cornerRadius: 22))
        .accessibilityElement(children: .combine)
    }

    private var number: Text {
        guard let value else { return Text(verbatim: "–") }
        guard let total else { return Text(value, format: .number) }
        let outOf = Text(verbatim: "/\(total.formatted())").foregroundStyle(Theme.textSecondary)
        return Text("\(Text(value, format: .number))\(outOf)")
    }

    private var spokenValue: String {
        guard let value else { return "not loaded" }
        guard let total else { return value.formatted() }
        return "\(value.formatted()) of \(total.formatted())"
    }
}

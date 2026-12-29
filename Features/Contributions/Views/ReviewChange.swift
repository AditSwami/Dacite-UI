//
//  ReviewChange.swift
//  Dacite-UI
//
//  How the daily average moved since the week before: an arrow and the percentage.
//

import SwiftUI

struct ReviewChange: View {
    /// Above zero is up, below is down.
    let percent: Int

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: percent > 0 ? "arrow.up" : "arrow.down")
            Text(abs(percent).formatted(.percent))
                .monospacedDigit()
        }
        .font(.headline)
        .foregroundStyle(percent > 0 ? Theme.good : Theme.badText)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(percent > 0 ? "up" : "down") \(abs(percent)) percent from the week before")
    }
}

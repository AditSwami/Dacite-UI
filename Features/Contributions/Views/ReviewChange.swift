//
//  ReviewChange.swift
//  Dacite-UI
//
//  How the daily average moved since the week before: an arrow and the same in words.
//

import SwiftUI

struct ReviewChange: View {
    let change: Double
    let trend: ReviewTrend

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .fontWeight(.bold)
                .accessibilityHidden(true)
            Text(text)
                .monospacedDigit()
        }
        .font(.subheadline)
        .foregroundStyle(tint)
    }

    private var icon: String {
        switch trend {
        case .up: return "arrow.up"
        case .steady: return "equal"
        case .down: return "arrow.down"
        }
    }

    private var tint: Color {
        switch trend {
        case .up: return Theme.good
        case .steady: return Theme.textSecondary
        case .down: return Theme.badText
        }
    }

    private var text: String {
        let amount = abs(change).formatted(.number.precision(.fractionLength(1)))
        switch trend {
        case .up: return "\(amount) more a day than last week"
        case .steady: return "Same as last week"
        case .down: return "\(amount) fewer a day than last week"
        }
    }
}

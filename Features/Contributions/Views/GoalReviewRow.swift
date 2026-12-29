//
//  GoalReviewRow.swift
//  Dacite-UI
//
//  One goal's week in the Summary layout: count, bar and last week's count.
//

import SwiftUI

struct GoalReviewRow: View {
    let goal: GoalReview
    /// The count that fills the bar.
    let scale: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(goal.title)
                    .font(.headline)
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Text(goal.count == 1 ? "1 task" : "\(goal.count) tasks")
                    .font(.subheadline)
                    .monospacedDigit()
                    .foregroundStyle(Theme.textSecondary)
            }
            ProgressView(value: Double(goal.count), total: Double(scale))
                .tint(Theme.textPrimary)
                .accessibilityHidden(true)
            HStack {
                Text("\(goal.previousCount) last week")
                    .font(.subheadline)
                    .monospacedDigit()
                    .foregroundStyle(Theme.textSecondary)
                Spacer()
                if goal.needsWork { NeedsWorkLabel() }
            }
        }
        .padding(.vertical, 6)
        .accessibilityElement(children: .combine)
    }
}

//
//  GoalCompareRow.swift
//  Dacite-UI
//
//  One goal's two weeks as two labelled bars, the shown week above the one before.
//

import SwiftUI

struct GoalCompareRow: View {
    let goal: GoalReview
    /// The count that fills a bar.
    let scale: Int
    /// Older weeks aren't "this" and "last" week.
    let isCurrentWeek: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(goal.title)
                .font(.headline)
                .foregroundStyle(Theme.textPrimary)
            Grid(alignment: .leading, horizontalSpacing: 10, verticalSpacing: 6) {
                bar(isCurrentWeek ? "This week" : "That week", count: goal.count, tint: Theme.accent)
                bar(isCurrentWeek ? "Last week" : "Week before", count: goal.previousCount, tint: Theme.textTertiary)
            }
            if goal.needsWork { NeedsWorkLabel() }
        }
        .padding(.vertical, 6)
        .accessibilityElement(children: .combine)
    }

    private func bar(_ label: String, count: Int, tint: Color) -> some View {
        GridRow {
            Text(label)
                .font(.caption)
                .foregroundStyle(Theme.textSecondary)
            ProgressView(value: Double(count), total: Double(scale))
                .tint(tint)
                .accessibilityHidden(true)
            Text(count, format: .number)
                .font(.caption)
                .monospacedDigit()
                .foregroundStyle(Theme.textSecondary)
                .gridColumnAlignment(.trailing)
        }
    }
}

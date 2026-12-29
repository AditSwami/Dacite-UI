//
//  ReviewStoryLayout.swift
//  Dacite-UI
//
//  Review layout 2, "Story": the week in words, then goals that open to their tasks. No chart.
//

import SwiftUI

struct ReviewStoryLayout: View {
    let review: WeekReview

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    Text(review.headline)
                        .font(.largeTitle.bold())
                        .foregroundStyle(Theme.textPrimary)
                    Text(summary)
                        .font(.title3)
                        .foregroundStyle(Theme.textSecondary)
                    Text(review.advice)
                        .font(.headline)
                        .foregroundStyle(Theme.accentText)
                }
                // The list rounds the section's corners; this keeps the first and last lines clear of them.
                .listRowInsets(EdgeInsets(top: 20, leading: 0, bottom: 20, trailing: 0))
            }
            .listRowBackground(Theme.background)
            Section {
                ForEach(review.goals) { goal in
                    ReviewStoryGoal(goal: goal)
                }
            } header: {
                SectionHeader(title: "Goals")
            }
            .daciteRows()
        }
        .daciteListStyle()
    }

    private var summary: String {
        let tasks = review.total == 1 ? "1 task" : "\(review.total) tasks"
        let average = review.average.formatted(.number.precision(.fractionLength(1)))
        return "You finished \(tasks), about \(average) a day. Last week it was \(review.previousTotal)."
    }
}

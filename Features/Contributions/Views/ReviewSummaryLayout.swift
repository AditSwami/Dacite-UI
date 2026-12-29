//
//  ReviewSummaryLayout.swift
//  Dacite-UI
//
//  Review layout 1, "Summary": average and graph, then advice, goals and completed tasks.
//

import SwiftUI

struct ReviewSummaryLayout: View {
    @Environment(ContributionStore.self) private var store
    let review: WeekReview
    /// One of `ContributionStore.reviewWeeks`.
    let week: Int

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 16) {
                    ReviewAverage(review: review)
                    WeekGraph(days: review.days, peak: review.busiestCount, period: store.reviewPeriod(of: week))
                }
                .padding(.vertical, 8)
            }
            .daciteRows()
            Section {
                VStack(alignment: .leading, spacing: 4) {
                    Text(review.headline)
                        .font(.headline)
                        .foregroundStyle(Theme.textPrimary)
                    Text(review.advice)
                        .font(.subheadline)
                        .foregroundStyle(Theme.textSecondary)
                }
            }
            .daciteRows()
            Section {
                ForEach(review.goals) { goal in
                    GoalReviewRow(goal: goal, scale: review.scale)
                }
            } header: {
                SectionHeader(title: "Goals")
            }
            .daciteRows()
            Section {
                if review.tasks.isEmpty { NothingFinishedRow() }
                ForEach(review.tasks) { task in
                    CompletedTaskRow(task: task)
                }
            } header: {
                SectionHeader(title: "Completed")
            }
            .daciteRows()
        }
        .daciteListStyle()
    }
}

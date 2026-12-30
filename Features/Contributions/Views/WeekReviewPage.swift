//
//  WeekReviewPage.swift
//  Dacite-UI
//
//  One week of the Review tab: the daily average and graph, then a card for each goal
//  with its two weeks and, folded away, the tasks finished for it. Tapping a bar narrows the page
//  to that day. Pulling down fetches it again.
//

import SwiftUI

struct WeekReviewPage: View {
    @Environment(ContributionStore.self) private var store
    let review: WeekReview
    /// One of `ContributionStore.reviewWeeks`.
    let week: Int

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 16) {
                    ReviewAverage(review: review)
                    WeekGraph(days: review.days, peak: review.busiestCount, average: review.exactAverage,
                              selectedDay: review.selectedDay?.date, period: store.reviewPeriod(of: week),
                              onSelect: store.selectReviewDay)
                }
                .padding(.vertical, 8)
            }
            .daciteRows()
            if review.selectedDay != nil && review.goals.isEmpty {
                Section {
                    Text("Nothing finished this day")
                        .foregroundStyle(Theme.textSecondary)
                } header: {
                    SectionHeader(title: "Goals")
                }
                .daciteRows()
            }
            ForEach(review.goals) { goal in
                Section {
                    GoalCompareRow(goal: goal, scale: review.scale, isCurrentWeek: week == 0)
                    if !goal.tasks.isEmpty {
                        GoalTasksDropdown(tasks: goal.tasks)
                    }
                } header: {
                    // One heading for all the goal cards, on the first.
                    if goal.id == review.goals.first?.id {
                        SectionHeader(title: "Goals")
                    }
                }
                .daciteRows()
            }
        }
        .daciteListStyle()
        .refreshable { await store.loadReviewWeek() }
        // Only on the shown week, so swiping away from a picked day doesn't buzz.
        .sensoryFeedback(.selection, trigger: review.selectedDay?.date) { _, _ in week == store.reviewWeek }
    }
}

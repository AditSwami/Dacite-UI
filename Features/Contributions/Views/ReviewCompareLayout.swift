//
//  ReviewCompareLayout.swift
//  Dacite-UI
//
//  Review layout 3, "Compare": this week against last week, overall and per goal.
//

import SwiftUI

struct ReviewCompareLayout: View {
    let review: WeekReview

    var body: some View {
        List {
            Section {
                HStack(spacing: 12) {
                    StatTile(value: review.total, label: "This week")
                    StatTile(value: review.previousTotal, label: "Last week")
                }
                .listRowInsets(EdgeInsets())
            }
            .listRowBackground(Theme.background)
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    ReviewChange(change: review.change, trend: review.trend)
                    Text(review.advice)
                        .foregroundStyle(Theme.textPrimary)
                }
            }
            .daciteRows()
            Section {
                ForEach(review.goals) { goal in
                    GoalCompareRow(goal: goal, scale: review.scale)
                }
            } header: {
                SectionHeader(title: "Goals")
            }
            .daciteRows()
            Section {
                NavigationLink {
                    CompletedTasksView(tasks: review.tasks)
                } label: {
                    HStack {
                        Text("Completed tasks")
                            .foregroundStyle(Theme.textPrimary)
                        Spacer()
                        Text(review.total, format: .number)
                            .monospacedDigit()
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
            }
            .daciteRows()
        }
        .daciteListStyle()
    }
}

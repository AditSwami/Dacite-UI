//
//  ReviewStoryGoal.swift
//  Dacite-UI
//
//  A goal in the Story layout: tap to see what was finished for it.
//

import SwiftUI

struct ReviewStoryGoal: View {
    let goal: GoalReview

    var body: some View {
        DisclosureGroup {
            if goal.tasks.isEmpty { NothingFinishedRow() }
            ForEach(goal.tasks) { task in
                CompletedTaskRow(task: task)
            }
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(goal.title)
                        .font(.headline)
                        .foregroundStyle(Theme.textPrimary)
                    if goal.needsWork { NeedsWorkLabel() }
                }
                Spacer()
                Text(goal.count, format: .number)
                    .monospacedDigit()
                    .foregroundStyle(Theme.textSecondary)
            }
        }
    }
}

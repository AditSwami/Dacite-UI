//
//  GoalRow.swift
//  Dacite-UI
//
//  One goal: progress, deadline and pace, and a small red warning when it's been left untouched.
//

import SwiftUI

struct GoalRow: View {
    let goal: GoalSummary

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(goal.title).font(.headline)
                Spacer()
                Text("\(goal.done)/\(goal.total)")
                    .font(.subheadline).monospacedDigit()
                    .foregroundStyle(Theme.textSecondary)
            }
            // Progress is data, not an action, so it's white, never accent.
            ProgressView(value: goal.progress)
                .tint(Theme.textPrimary)
            HStack(spacing: 6) {
                Text("Due " + goal.due.formatted(.dateTime.month(.abbreviated).day()))
                Text("·").accessibilityHidden(true)
                Text(goal.isOnPace ? "On pace" : "Behind pace")
                Image(systemName: goal.isOnPace ? "checkmark" : "xmark")
                    .fontWeight(.bold)
                    .imageScale(.small)
                    .foregroundStyle(goal.isOnPace ? Theme.good : Theme.bad)
                    .accessibilityHidden(true)
            }
            .foregroundStyle(Theme.textSecondary)
        }
        .font(.subheadline)
        .padding(.vertical, 6)
    }
}

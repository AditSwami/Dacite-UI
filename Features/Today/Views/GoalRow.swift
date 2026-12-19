//
//  GoalRow.swift
//  Dacite-UI
//
//  One goal: progress, deadline and pace, and a small red warning when it's been left untouched.
//

import SwiftUI

struct GoalRow: View {
    @Environment(TodayStore.self) private var store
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
            if let days = store.staleDays(goal) {
                // HStack, not Label: in a List, Label pads its icon into a wide column.
                HStack(spacing: 4) {
                    Image(systemName: "exclamationmark.triangle.fill")
                    Text("Untouched for \(days) days")
                }
                .font(.footnote)
                .foregroundStyle(Theme.bad)
                .accessibilityElement(children: .combine)
            }
        }
        .font(.subheadline)
        .padding(.vertical, 6)
    }
}

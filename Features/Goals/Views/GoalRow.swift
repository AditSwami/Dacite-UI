//
//  GoalRow.swift
//  Dacite-UI
//
//  One goal: progress, deadline and pace. The goal is what the backend sent; its counts come from
//  SessionCoordinator and its pace from GoalStore.
//

import SwiftUI

struct GoalRow: View {
    @Environment(GoalStore.self) private var store
    @Environment(SessionCoordinator.self) private var session
    let goal: Goal

    var body: some View {
        let isOnPace = store.isOnPace(goal)
        let counts = session.taskCounts(for: goal)
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(goal.title).font(.headline).foregroundStyle(Theme.textPrimary)
                Spacer()
                Text(counts.map { "\($0.done)/\($0.total)" } ?? "–")
                    .font(.subheadline).monospacedDigit()
                    .foregroundStyle(Theme.textSecondary)
                    .accessibilityLabel(counts.map { "\($0.done) of \($0.total) tasks done" } ?? "Task count not loaded")
            }
            // Progress is data, not an action, so it's white, never accent.
            ProgressView(value: counts?.progress ?? 0)
                .tint(Theme.textPrimary)
            HStack(spacing: 6) {
                Text("Due " + goal.deadline.formatted(.dateTime.month(.abbreviated).day()))
                Text("·").accessibilityHidden(true)
                Text(isOnPace ? "On pace" : "Behind pace")
                Image(systemName: isOnPace ? "checkmark" : "xmark")
                    .fontWeight(.bold)
                    .imageScale(.small)
                    .foregroundStyle(isOnPace ? Theme.good : Theme.bad)
                    .accessibilityHidden(true)
            }
            .foregroundStyle(Theme.textSecondary)
        }
        .font(.subheadline)
        .padding(.vertical, 6)
    }
}

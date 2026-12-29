//
//  GoalRow.swift
//  Dacite-UI
//
//  One goal: progress, deadline and pace. The goal is what the backend sent; its counts and pace
//  come from GoalStore.
//

import SwiftUI

struct GoalRow: View {
    @Environment(GoalStore.self) private var store
    let goal: Goal

    var body: some View {
        let isOnPace = store.isOnPace(goal)
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(goal.title).font(.headline).foregroundStyle(Theme.textPrimary)
                Spacer()
                Text("\(store.done(goal))/\(store.total(goal))")
                    .font(.subheadline).monospacedDigit()
                    .foregroundStyle(Theme.textSecondary)
            }
            // Progress is data, not an action, so it's white, never accent.
            ProgressView(value: store.progress(goal))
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

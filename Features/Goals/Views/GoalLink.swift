//
//  GoalLink.swift
//  Dacite-UI
//
//  One active goal on Today: tapping opens it; pressing and holding offers Edit and Delete.
//

import SwiftUI

struct GoalLink: View {
    @Environment(SessionCoordinator.self) private var session
    let goal: Goal
    let onEdit: () -> Void
    @State private var confirmsDelete = false

    var body: some View {
        NavigationLink(value: goal) { GoalRow(goal: goal) }
            .contextMenu {
                Button("Edit", systemImage: "pencil", action: onEdit)
                Button("Delete", systemImage: "trash", role: .destructive) { confirmsDelete = true }
            }
            .confirmationDialog("Delete “\(goal.title)”?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                Button("Delete Goal", role: .destructive) { Task { await session.deleteGoal(goal) } }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This also deletes its tasks and inbox suggestions, and can’t be undone.")
            }
    }
}

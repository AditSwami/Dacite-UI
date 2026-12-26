//
//  TaskTimelineRow.swift
//  Dacite-UI
//
//  One task on a goal's timeline: a checkbox on the vertical line that completes it, then a link
//  that opens it, showing its title and due date.
//

import SwiftUI

struct TaskTimelineRow: View {
    @Environment(TaskStore.self) private var store
    let task: GoalTask
    /// The first task in its group has no divider above it.
    let isFirst: Bool

    var body: some View {
        let isDone = store.isDone(task)
        let isOverdue = store.isOverdue(task)
        HStack(spacing: 12) {
            rail(isDone: isDone, isOverdue: isOverdue)
            NavigationLink(value: task) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(task.title)
                        .font(.headline)
                        .strikethrough(isDone)
                        .foregroundStyle(isDone ? Theme.textSecondary : Theme.textPrimary)
                    InfoTile(systemImage: "calendar", text: DueDateText.string(for: task.deadline),
                             tint: isOverdue ? Theme.bad : Theme.textSecondary)
                }
                .padding(.vertical, 12)
            }
            .overlay(alignment: .top) {
                if !isFirst { Divider().overlay(Theme.textTertiary) }
            }
        }
        // No vertical insets, so the line runs unbroken from row to row.
        .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20))
        .listRowSeparator(.hidden)
    }

    /// The line above and below share the leftover height equally, which centers the checkbox on the task.
    private func rail(isDone: Bool, isOverdue: Bool) -> some View {
        VStack(spacing: 0) {
            line
            Button {
                withAnimation(.snappy) { store.toggle(task) }
            } label: {
                checkbox(isDone: isDone, isOverdue: isOverdue)
                    .contentShape(.rect.inset(by: -10))   // easier to hit than the circle alone
            }
            .buttonStyle(.borderless)   // keeps its own tap inside a row with a NavigationLink
            .accessibilityLabel(isDone ? "Mark not done: \(task.title)" : "Mark done: \(task.title)")
            line
        }
    }

    private var line: some View {
        Rectangle().fill(Theme.textTertiary).frame(width: 2)
    }

    private func checkbox(isDone: Bool, isOverdue: Bool) -> some View {
        Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
            .font(.title3)
            .symbolRenderingMode(.palette)   // white tick on an accent circle
            .foregroundStyle(isDone ? Theme.onAccent : (isOverdue ? Theme.bad : Theme.textTertiary),
                             isDone ? Theme.accent : (isOverdue ? Theme.bad : Theme.textTertiary))
            .contentTransition(.symbolEffect(.replace))
    }
}

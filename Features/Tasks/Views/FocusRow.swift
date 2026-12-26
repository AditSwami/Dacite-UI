//
//  FocusRow.swift
//  Dacite-UI
//
//  One focus task: a checkbox that completes it, and a link that opens it.
//

import SwiftUI

struct FocusRow: View {
    @Environment(TaskStore.self) private var store
    @Environment(SessionCoordinator.self) private var session
    let task: GoalTask

    var body: some View {
        let isDone = store.isDone(task)
        let isOverdue = store.isOverdue(task)
        HStack(spacing: 12) {
            Button {
                Task { await session.toggleTask(task) }
            } label: {
                Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .symbolRenderingMode(.palette)   // white tick on an accent circle
                    .foregroundStyle(isDone ? Theme.onAccent : (isOverdue ? Theme.bad : Theme.textTertiary),
                                     isDone ? Theme.accent : (isOverdue ? Theme.bad : Theme.textTertiary))
                    .contentTransition(.symbolEffect(.replace))
                    .frame(minWidth: 28, minHeight: 44)
            }
            .buttonStyle(.borderless)   // keeps its own tap inside a row with a NavigationLink
            .accessibilityLabel(isDone ? "Mark not done: \(task.title)" : "Mark done: \(task.title)")

            NavigationLink(value: task) {
                VStack(alignment: .leading, spacing: 2) {
                    TaskTitle(title: task.title, isDone: isDone)
                    Text("\(Text(isDone ? "Done" : DueDateText.string(for: task.deadline)).foregroundStyle(isOverdue ? Theme.badText : Theme.textSecondary))")
                        .font(.subheadline)
                        .foregroundStyle(Theme.textSecondary)
                }
            }
        }
        .animation(.snappy, value: isDone)
    }
}

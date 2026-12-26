//
//  GoalTaskRow.swift
//  Dacite-UI
//
//  One task on a goal's page, in the same style as GoalRow: a checkbox that completes it, then a link
//  that opens it, showing its title and due date.
//

import SwiftUI

struct GoalTaskRow: View {
    @Environment(TaskStore.self) private var store
    let task: GoalTask

    var body: some View {
        let isDone = store.isDone(task)
        let isOverdue = store.isOverdue(task)
        HStack(spacing: 12) {
            Button {
                withAnimation(.snappy) { store.toggle(task) }
            } label: {
                Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .symbolRenderingMode(.palette)   // white tick on an accent circle
                    .foregroundStyle(isDone ? Theme.onAccent : (isOverdue ? Theme.bad : Theme.textTertiary),
                                     isDone ? Theme.accent : (isOverdue ? Theme.bad : Theme.textTertiary))
                    .contentTransition(.symbolEffect(.replace))
                    .contentShape(.rect.inset(by: -10))   // easier to hit than the circle alone
            }
            .buttonStyle(.borderless)   // keeps its own tap inside a row with a NavigationLink
            .accessibilityLabel(isDone ? "Mark not done: \(task.title)" : "Mark done: \(task.title)")

            NavigationLink(value: task) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(task.title)
                        .font(.headline)
                        .strikethrough(isDone)
                        .foregroundStyle(isDone ? Theme.textSecondary : Theme.textPrimary)
                    Text(DueDateText.string(for: task.deadline))
                        .font(.subheadline)
                        .foregroundStyle(isOverdue ? Theme.badText : Theme.textSecondary)
                }
            }
        }
        .listRowInsets(EdgeInsets(top: 10, leading: 14, bottom: 10, trailing: 14))
    }
}

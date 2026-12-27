//
//  GoalTaskRow.swift
//  Dacite-UI
//
//  One task, on a goal's page and in Today's Focus, in the same style as GoalRow: a checkbox that completes it,
//  then a link that opens it, showing its title, its due date and, if asked, the goal it's from.
//

import SwiftUI

struct GoalTaskRow: View {
    @Environment(TaskStore.self) private var store
    @Environment(SessionCoordinator.self) private var session
    let task: GoalTask
    /// Shown in a tile under the due date. Leave it out where the goal is already clear.
    var goalName: String? = nil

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
                    .contentShape(.rect.inset(by: -10))   // easier to hit than the circle alone
            }
            .buttonStyle(.borderless)   // keeps its own tap inside a row with a NavigationLink
            .accessibilityLabel(isDone ? "Mark not done: \(task.title)" : "Mark done: \(task.title)")

            NavigationLink(value: task) {
                VStack(alignment: .leading, spacing: 4) {
                    TaskTitle(title: task.title, isDone: isDone)
                        .font(.headline)
                    Text(DueDateText.string(for: task.deadline))
                        .font(.subheadline)
                        .foregroundStyle(isOverdue ? Theme.badText : Theme.textSecondary)
                    if let goalName {
                        InfoTile(systemImage: "target", text: goalName, tint: Theme.accentText)
                            .padding(.top, 4)
                    }
                }
            }
        }
        .animation(.snappy, value: isDone)
        .listRowInsets(EdgeInsets(top: 10, leading: 14, bottom: 10, trailing: 14))
    }
}

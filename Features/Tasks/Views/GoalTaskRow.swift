//
//  GoalTaskRow.swift
//  Dacite-UI
//
//  One task, on a goal's page and in Today's Focus, in the same style as GoalRow: a checkbox that completes it (a trash can once deleted),
//  then a link that opens it, showing its title and due date. Swiping it right completes it too. Given a goal's name, both are shown as tiles.
//

import SwiftUI

struct GoalTaskRow: View {
    @Environment(TaskStore.self) private var store
    @Environment(SessionCoordinator.self) private var session
    /// False in a placeholder's sample rows, which must not offer a swipe.
    @Environment(\.isEnabled) private var isEnabled
    let task: GoalTask
    /// Shown in a tile next to the due date, which becomes a tile too. Leave it out where the goal is already clear.
    var goalName: String? = nil
    var showsSubtaskCount = false
    var allowsDelete = false

    var body: some View {
        let isDone = store.isDone(task)
        let isDeleted = store.isDeleted(task)
        let isOverdue = store.isOverdue(task)
        HStack(spacing: 12) {
            Button {
                Task { await session.toggleTask(task) }
            } label: {
                Image(systemName: isDeleted ? "trash.circle" : (isDone ? "checkmark.circle.fill" : "circle"))
                    .font(.title3)
                    .symbolRenderingMode(.palette)   // white tick on an accent circle
                    .foregroundStyle(isDone ? Theme.onAccent : (isOverdue ? Theme.bad : Theme.textTertiary),
                                     isDone ? Theme.accent : (isOverdue ? Theme.bad : Theme.textTertiary))
                    .contentTransition(.symbolEffect(.replace))
                    .contentShape(.rect.inset(by: -10))   // easier to hit than the circle alone
            }
            .buttonStyle(.borderless)   // keeps its own tap inside a row with a NavigationLink
            .accessibilityLabel(isDeleted ? "Restore: \(task.title)" : isDone ? "Mark not done: \(task.title)" : "Mark done: \(task.title)")

            NavigationLink(value: task) {
                VStack(alignment: .leading, spacing: 4) {
                    TaskTitle(title: task.title, isDone: isDone || isDeleted)
                        .font(.headline)
                    let dueDate = DueDateText.string(for: task.deadline)
                    let dueTint = isOverdue ? Theme.badText : Theme.textSecondary
                    if let goalName {
                        HStack(spacing: 6) {
                            InfoTile(systemImage: "calendar", text: dueDate, tint: dueTint)
                                .layoutPriority(1)   // a long goal name is cut short, never the date
                            InfoTile(systemImage: "target", text: goalName, tint: Theme.accentText)
                        }
                        .padding(.top, 4)
                    } else {
                        Text(dueDate)
                            .font(.subheadline)
                            .foregroundStyle(dueTint)
                    }
                    if showsSubtaskCount {
                        let count = store.openSubtaskCount(for: task)
                        if count > 0 {
                            Text(count == 1 ? "1 subtask left" : "\(count) subtasks left")
                                .font(.subheadline)
                                .monospacedDigit()
                                .foregroundStyle(Theme.textSecondary)
                        }
                    }
                }
            }
        }
        .animation(.snappy, value: isDone)
        .animation(.snappy, value: isDeleted)
        .listRowInsets(EdgeInsets(top: 10, leading: 14, bottom: 10, trailing: 14))
        .swipeActions {
            if allowsDelete && isEnabled && store.canRemove(task) {
                Button("Delete", systemImage: "trash") { Task { await store.delete(task) } }
                    .tint(Theme.bad)
            }
        }
        .swipeActions(edge: .leading) {
            if isEnabled && store.canRemove(task) {
                Button("Done", systemImage: "checkmark") { Task { await session.toggleTask(task) } }
                    .tint(Theme.accent)
            }
        }
    }
}

//
//  TaskTimelineRow.swift
//  Dacite-UI
//
//  One stop on a goal's timeline: a checkbox on the vertical line, then the task's title,
//  a short description and due date. Tapping anywhere on it marks the task done, or not done again.
//

import SwiftUI

struct TaskTimelineRow: View {
    @Environment(TaskStore.self) private var store
    let task: GoalTask
    /// The line starts at the first checkbox and ends at the last one.
    let isFirst: Bool
    let isLast: Bool

    /// Space above the checkbox, which centers it on the title's first line.
    private let checkboxTop: CGFloat = 11

    var body: some View {
        let isDone = store.isDone(task)
        let isOverdue = store.isOverdue(task)
        Button {
            withAnimation(.snappy) { store.toggle(task) }
        } label: {
            HStack(alignment: .top, spacing: 12) {
                rail(isDone: isDone, isOverdue: isOverdue)
                VStack(alignment: .leading, spacing: 4) {
                    Text(task.title)
                        .font(.headline)
                        .strikethrough(isDone)
                        .foregroundStyle(isDone ? Theme.textSecondary : Theme.textPrimary)
                    if let description = task.description, !description.isEmpty {
                        Text(description)
                            .lineLimit(2)
                            .foregroundStyle(Theme.textSecondary)
                    }
                    Text(isDone ? "Done" : DueDateText.string(for: task.deadline))
                        .foregroundStyle(isOverdue ? Theme.bad : Theme.textSecondary)
                }
                .font(.subheadline)
                .multilineTextAlignment(.leading)
                .padding(.vertical, 12)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        // No vertical insets or separators, so the line runs unbroken from row to row.
        .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
        .listRowSeparator(.hidden)
        .accessibilityHint(isDone ? "Marks it not done" : "Marks it done")
    }

    private func rail(isDone: Bool, isOverdue: Bool) -> some View {
        VStack(spacing: 0) {
            line.frame(height: checkboxTop).opacity(isFirst ? 0 : 1)
            Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                .font(.title3)
                .symbolRenderingMode(.palette)   // white tick on an accent circle
                .foregroundStyle(isDone ? Theme.onAccent : (isOverdue ? Theme.bad : Theme.textTertiary),
                                 isDone ? Theme.accent : (isOverdue ? Theme.bad : Theme.textTertiary))
                .contentTransition(.symbolEffect(.replace))
            line.opacity(isLast ? 0 : 1)
        }
    }

    private var line: some View {
        Rectangle().fill(Theme.textTertiary).frame(width: 2)
    }
}

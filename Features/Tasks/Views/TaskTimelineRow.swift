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
    let isLast: Bool

    /// Space between the checkbox and the line on either side of it.
    private let checkboxGap: CGFloat = 5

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
        VStack(spacing: checkboxGap) {
            line(roundsTop: isFirst, roundsBottom: true)
            Button {
                withAnimation(.snappy) { store.toggle(task) }
            } label: {
                checkbox(isDone: isDone, isOverdue: isOverdue)
                    .contentShape(.rect.inset(by: -10))   // easier to hit than the circle alone
            }
            .buttonStyle(.borderless)   // keeps its own tap inside a row with a NavigationLink
            .accessibilityLabel(isDone ? "Mark not done: \(task.title)" : "Mark done: \(task.title)")
            line(roundsTop: true, roundsBottom: isLast)
        }
    }

    /// Its loose ends are rounded; where it meets the next task's line it stays square, so the join doesn't show.
    private func line(roundsTop: Bool, roundsBottom: Bool) -> some View {
        let top: CGFloat = roundsTop ? 1 : 0
        let bottom: CGFloat = roundsBottom ? 1 : 0
        return UnevenRoundedRectangle(topLeadingRadius: top, bottomLeadingRadius: bottom,
                                      bottomTrailingRadius: bottom, topTrailingRadius: top)
            .fill(Theme.textTertiary)
            .frame(width: 2)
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

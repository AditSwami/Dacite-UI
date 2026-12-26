//
//  TaskTimelineGroup.swift
//  Dacite-UI
//
//  One stretch of a goal's timeline: its heading, then its tasks, whose checkboxes are joined
//  by a line that stops just before the next heading.
//

import SwiftUI

struct TaskTimelineGroup: View {
    let group: GoalTaskGroup
    let isFirst: Bool
    let isLast: Bool

    /// Space between a heading and the line, the same above and below it.
    private let gap: CGFloat = 10
    /// Space between the timeline and the card's top and bottom edges.
    private let cardPadding: CGFloat = 16

    /// Separate list rows, because a list row can only open one task.
    @ViewBuilder var body: some View {
        Text(group.title)
            .foregroundStyle(Theme.textSecondary)
            .accessibilityAddTraits(.isHeader)
            .padding(.top, isFirst ? cardPadding : gap)
            .padding(.bottom, gap)
            // No vertical insets: they would make the gaps around the line uneven.
            .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20))
            .listRowSeparator(.hidden)
        ForEach(group.tasks) { task in
            TaskTimelineRow(task: task, isFirst: task == group.tasks.first, isLast: task == group.tasks.last)
                .padding(.bottom, isLast && task == group.tasks.last ? cardPadding : 0)
        }
    }
}

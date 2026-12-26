//
//  TaskTimeline.swift
//  Dacite-UI
//
//  A goal's tasks as a vertical timeline, grouped by when they're due. Fetches them when it appears.
//  TaskStore decides the groups and their order.
//

import SwiftUI

struct TaskTimeline: View {
    @Environment(TaskStore.self) private var store
    let goal: Goal

    var body: some View {
        Group {
            if let error = store.goalTasksError {
                MessageLabel(text: error)
            } else if let groups = store.taskGroups(for: goal) {
                ForEach(groups) { group in
                    TaskTimelineGroup(group: group, isFirst: group == groups.first, isLast: group == groups.last)
                }
                if groups.isEmpty {
                    Text("No tasks available right now")
                        .foregroundStyle(Theme.textSecondary)
                        .frame(maxWidth: .infinity, minHeight: 88)
                }
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, minHeight: 88)
            }
        }
        .task(id: goal.id) { await store.loadTasks(for: goal) }
    }
}

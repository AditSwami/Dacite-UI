//
//  TaskTimeline.swift
//  Dacite-UI
//
//  The list rows for a goal's tasks, joined into a vertical timeline. Fetches them when it appears.
//  TaskStore decides which tasks there are and their order.
//

import SwiftUI

struct TaskTimeline: View {
    @Environment(TaskStore.self) private var store
    let goal: Goal

    var body: some View {
        Group {
            if let error = store.goalTasksError {
                MessageLabel(text: error)
            } else if let tasks = store.tasks(for: goal) {
                ForEach(tasks) { task in
                    TaskTimelineRow(task: task, isFirst: task == tasks.first, isLast: task == tasks.last)
                }
                if tasks.isEmpty {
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

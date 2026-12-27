//
//  SameDayTasks.swift
//  Dacite-UI
//
//  The list rows on Add Task for the other tasks due on the chosen day. Fetches every goal's tasks
//  when it appears. TaskStore decides which ones match.
//

import SwiftUI

struct SameDayTasks: View {
    @Environment(TaskStore.self) private var store
    @Environment(GoalStore.self) private var goals
    let day: Date

    var body: some View {
        Group {
            if let tasks = store.tasks(dueOn: day, for: goals.goals) {
                ForEach(tasks) { Text($0.title) }
                if tasks.isEmpty {
                    Text("Nothing else is due this day")
                        .foregroundStyle(Theme.textSecondary)
                }
            } else {
                Text("Can’t check for other tasks yet")
                    .foregroundStyle(Theme.textSecondary)
            }
        }
        .task(id: goals.goals) { await store.loadTasks(for: goals.goals) }
    }
}

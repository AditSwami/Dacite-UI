//
//  SameDayTasks.swift
//  Dacite-UI
//
//  The list rows on Add Task for the other tasks due on the chosen day. Fetches every goal's tasks
//  when it appears. TaskStore decides which ones match. Styled like GoalTaskRow in Today's Focus, without the
//  checkbox and due date.
//

import SwiftUI

struct SameDayTasks: View {
    @Environment(TaskStore.self) private var store
    @Environment(GoalStore.self) private var goals
    let day: Date

    var body: some View {
        Group {
            if let tasks = store.tasks(dueOn: day, for: goals.goals) {
                ForEach(tasks) { task in
                    VStack(alignment: .leading, spacing: 8) {
                        TaskTitle(title: task.title, isDone: store.isDone(task))
                            .font(.headline)
                        if let goalName = goals.shortName(for: task.gid) {
                            InfoTile(systemImage: "target", text: goalName, tint: Theme.accentText)
                        }
                    }
                    .accessibilityElement(children: .combine)
                    .listRowInsets(EdgeInsets(top: 10, leading: 20, bottom: 10, trailing: 20))
                }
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

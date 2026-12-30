//
//  SameDayTasks.swift
//  Dacite-UI
//
//  The list rows on Add Task and on an inbox suggestion for what else is due on the chosen day: tasks, then
//  any suggestions passed in. Fetches every goal's tasks
//  when it appears. TaskStore decides which ones match. Styled like GoalTaskRow in Today's Focus, without the
//  checkbox and due date.
//

import SwiftUI

struct SameDayTasks: View {
    @Environment(TaskStore.self) private var store
    @Environment(GoalStore.self) private var goals
    let day: Date
    /// Inbox suggestions due that day, listed after the tasks.
    var suggestions: [InboxItem] = []

    var body: some View {
        Group {
            if let tasks = store.tasks(dueOn: day, for: goals.goals) {
                ForEach(tasks) { task in
                    row(title: task.title, isDone: store.isDone(task), goalID: task.gid)
                }
                if tasks.isEmpty && suggestions.isEmpty {
                    Text("Nothing else is due this day")
                        .foregroundStyle(Theme.textSecondary)
                }
            } else {
                Text("Can’t check for other tasks yet")
                    .foregroundStyle(Theme.textSecondary)
            }
            ForEach(suggestions) { row(title: $0.title, goalID: $0.gid, isSuggestion: true) }
        }
        .task(id: goals.goals) { await store.loadTasks(for: goals.goals) }
    }

    private func row(title: String, isDone: Bool = false, goalID: Goal.ID, isSuggestion: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            TaskTitle(title: title, isDone: isDone)
                .font(.headline)
            HStack(spacing: 6) {
                if let goalName = goals.shortName(for: goalID) {
                    InfoTile(systemImage: "target", text: goalName, tint: Theme.accentText)
                }
                if isSuggestion {
                    InfoTile(systemImage: "tray", text: "In inbox")
                        .layoutPriority(1)   // a long goal name is cut short, never this
                }
            }
        }
        .accessibilityElement(children: .combine)
        .listRowInsets(EdgeInsets(top: 10, leading: 20, bottom: 10, trailing: 20))
    }
}

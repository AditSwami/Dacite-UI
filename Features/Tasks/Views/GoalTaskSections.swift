//
//  GoalTaskSections.swift
//  Dacite-UI
//
//  A goal's tasks as list sections, one per stretch of time (Overdue, Today…), styled like Today's Goals.
//  TaskStore decides the groups and their order; GoalView fetches the tasks.
//

import SwiftUI

struct GoalTaskSections: View {
    @Environment(TaskStore.self) private var store
    let goal: Goal

    var body: some View {
        if let error = store.removeError {
            Section { MessageLabel(text: error) }
                .daciteRows()
        }
        if let error = store.goalTasksError {
            Section { MessageLabel(text: error) }
                .daciteRows()
        } else if let groups = store.taskGroups(for: goal) {
            ForEach(groups) { group in
                Section {
                    ForEach(group.tasks) { task in
                        GoalTaskRow(task: task)
                            .swipeActions {
                                Button("Delete", systemImage: "trash", role: .destructive) { Task { await store.delete(task) } }
                                    .tint(Theme.bad)
                            }
                            .listRowBackground(SwipeRowBackground(isFirst: task.id == group.tasks.first?.id,
                                                                  isLast: task.id == group.tasks.last?.id))
                    }
                } header: {
                    SectionHeader(title: group.title)
                }
                .daciteRows()
            }
            if groups.isEmpty {
                Section {
                    Text("No tasks available right now")
                        .foregroundStyle(Theme.textSecondary)
                        .frame(maxWidth: .infinity, minHeight: 88)
                }
                .daciteRows()
            }
        } else {
            Section {
                ProgressView()
                    .frame(maxWidth: .infinity, minHeight: 88)
            }
            .daciteRows()
        }
    }
}

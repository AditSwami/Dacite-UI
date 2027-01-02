//
//  TaskView.swift
//  Dacite-UI
//
//  One task, opened from Today's Focus or a goal's page: its title, when it's due and its description,
//  with a Done button that completes it and an Edit button. UndoBar puts a completed or deleted task back.
//

import SwiftUI

struct TaskView: View {
    @Environment(TaskStore.self) private var store
    @Environment(SessionCoordinator.self) private var session
    /// As it was when the page was opened.
    let task: GoalTask
    @State private var showsEdit = false

    var body: some View {
        let task = store.latest(task)
        let isDone = store.isDone(task)
        let isDeleted = store.isDeleted(task)
        let isParent = task.parentId == nil
        let subtasks = store.subtasks(of: task)
        let hasOpenSubtasks = store.openSubtaskCount(for: task) > 0
        List {
            Section {
                PageHeader(title: task.title, deadline: task.deadline, description: task.description,
                           isOverdue: store.isOverdue(task))
                    // The list rounds the section's top corners; this keeps the title's first letter clear of them.
                    .listRowInsets(EdgeInsets(top: 16, leading: 0, bottom: 0, trailing: 0))
                if let error = store.removeError {
                    MessageLabel(text: error)
                        .listRowInsets(EdgeInsets(top: 20, leading: 0, bottom: 0, trailing: 0))
                }
                if hasOpenSubtasks && !isDone && !isDeleted {
                    Text(ErrorMessages.finishSubtasksFirst)
                        .font(.subheadline)
                        .foregroundStyle(Theme.textSecondary)
                        .listRowInsets(EdgeInsets(top: 12, leading: 0, bottom: 0, trailing: 0))
                }
                // In the page, not pinned to the bottom: UndoBar would cover it there.
                Button {
                    Task { await session.toggleTask(task) }
                } label: {
                    if isDeleted { Label("Deleted", systemImage: "trash") }
                    else if isDone { Label("Completed", systemImage: "checkmark") } else { Text("Done") }
                }
                .buttonStyle(.primary)
                .disabled(isDone || isDeleted || hasOpenSubtasks)
                // The list rounds the section's bottom corners; this keeps the button clear of them.
                .listRowInsets(EdgeInsets(top: 24, leading: 0, bottom: 28, trailing: 0))
            }
            .listRowSeparator(.hidden)
            .listRowBackground(Color.clear)
            if isParent && !subtasks.isEmpty {
                Section {
                    ForEach(subtasks) { subtask in
                        GoalTaskRow(task: subtask, allowsDelete: true)
                            .listRowBackground(SwipeRowBackground(isFirst: subtask.id == subtasks.first?.id,
                                                                  isLast: subtask.id == subtasks.last?.id))
                    }
                } header: {
                    SectionHeader(title: "Subtasks")
                }
                .daciteRows()
            }
        }
        .daciteListStyle()
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 0) {
                UndoBar()
                if isParent && !isDone && !isDeleted { QuickAddBar(parent: task) }
            }
        }
        .task(id: task.gid) {
            if isParent && store.goalTasks[task.gid] == nil { await store.loadTasks(for: task.gid) }
        }
        .animation(.snappy, value: isDone)
        .animation(.snappy, value: isDeleted)
        .navigationTitle(task.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(removing: .title)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit") { showsEdit = true }
                    .disabled(isDone || isDeleted)   // the backend refuses changes to these
                    .accessibilityLabel("Edit task")
            }
        }
        .navigationDestination(isPresented: $showsEdit) { EditTaskView(task: task) }
    }
}

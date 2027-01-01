//
//  GoalView.swift
//  Dacite-UI
//
//  One goal, opened from Today: its title, when it's due, its description, a line of
//  recent progress and its tasks, with buttons to edit the goal and add a task, and a quick add bar.
//

import SwiftUI

struct GoalView: View {
    @Environment(GoalStore.self) private var store
    @Environment(TaskStore.self) private var tasks
    @Environment(SessionCoordinator.self) private var session
    let goal: Goal
    @State private var showsEditGoal = false
    @State private var showsAddTask = false

    var body: some View {
        // The page was opened with a copy; an edit shows up in the store's.
        let goal = store.latest(goal)
        List {
            Section {
                PageHeader(title: goal.title, deadline: goal.deadline, description: goal.description)
                    // The list rounds the section's top corners; this keeps the title's first letter clear of them.
                    .listRowInsets(EdgeInsets(top: 16, leading: 0, bottom: 0, trailing: 0))
                GoalProgressLine(goalID: goal.id)
                    // The list rounds the section's bottom corners; this keeps the line's ends clear of them.
                    .listRowInsets(EdgeInsets(top: 12, leading: 0, bottom: 20, trailing: 0))
            }
            .listRowSeparator(.hidden)
            .listRowBackground(Color.clear)
            .listSectionSpacing(0)

            GoalTaskSections(goal: goal)
        }
        .daciteListStyle()
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 0) {
                UndoBar()
                QuickAddBar(goal: goal)
            }
        }
        .refreshable { await session.reload(goal) }
        .animation(.snappy, value: tasks.taskGroups(for: goal))
        .task(id: goal.id) { await tasks.loadTasks(for: goal) }
        .navigationTitle(goal.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(removing: .title)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Add task", systemImage: "plus") { showsAddTask = true }
            }
            // Without it, the system joins both buttons into one glass capsule.
            ToolbarSpacer(.fixed, placement: .topBarTrailing)
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit") { showsEditGoal = true }
                    .accessibilityLabel("Edit goal")
            }
        }
        .navigationDestination(isPresented: $showsEditGoal) { EditGoalView(goal: goal) }
        .navigationDestination(isPresented: $showsAddTask) { AddTaskView(goal: goal) }
    }
}

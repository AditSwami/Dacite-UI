//
//  GoalView.swift
//  Dacite-UI
//
//  One goal, opened from Today: its title, when it's due, its description, a line of
//  recent progress and its tasks, with buttons to edit the goal and add a task.
//

import SwiftUI

struct GoalView: View {
    @Environment(TaskStore.self) private var tasks
    @Environment(SessionCoordinator.self) private var session
    let goal: Goal
    @State private var showsEditGoal = false
    @State private var showsAddTask = false

    var body: some View {
        List {
            // In the page, not the navigation bar: the bar cuts long goal titles off after one line.
            Section {
                VStack(alignment: .leading, spacing: 4) {
                    Text(goal.title)
                        .font(.largeTitle.bold())
                        .foregroundStyle(Theme.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                    Text(DueDateText.string(for: goal.deadline))
                        .font(.headline)
                        .foregroundStyle(Theme.textSecondary)
                    if !goal.description.isEmpty {
                        Text(goal.description)
                            .foregroundStyle(Theme.textSecondary)
                            .padding(.top, 8)
                    }
                }
                .listRowInsets(EdgeInsets())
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
        .navigationDestination(isPresented: $showsEditGoal) { PlaceholderScreen(title: "Edit Goal", systemImage: "pencil") }
        .navigationDestination(isPresented: $showsAddTask) { AddTaskView(goal: goal) }
    }
}

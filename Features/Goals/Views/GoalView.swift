//
//  GoalView.swift
//  Dacite-UI
//
//  One goal, opened from Today: its title, its description and a timeline of its tasks,
//  with buttons to edit the goal and add a task.
//

import SwiftUI

struct GoalView: View {
    let goal: Goal
    @State private var showsEditGoal = false
    @State private var showsAddTask = false

    var body: some View {
        List {
            // In the page, not the navigation bar: the bar cuts long goal titles off after one line.
            Section {
                Text(goal.title)
                    .font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)
                    .listRowInsets(EdgeInsets())
            }
            .listRowBackground(Color.clear)

            Section {
                Text(goal.description)
                    .padding(.vertical, 4)
            } header: {
                SectionHeader(title: "Description")
            }
            .daciteRows()

            Section {
                TaskTimeline(goal: goal)
            } header: {
                SectionHeader(title: "Tasks")
            }
            .daciteRows()
        }
        .daciteListStyle()
        .environment(\.defaultMinListRowHeight, 0)   // the timeline sets its own spacing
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

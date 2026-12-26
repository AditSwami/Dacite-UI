//
//  TodayView.swift
//  Dacite-UI
//
//  The Today tab. Not a feature: a screen that puts features together. Native large-title nav bar
//  (date as subtitle, Queue button), then Contributions, an Inbox shortcut when it's full, Goals
//  (least worked first) and focus Tasks. Display only: each feature's store decides.
//

import SwiftUI

struct TodayView: View {
    @Environment(GoalStore.self) private var goals
    @Environment(TaskStore.self) private var tasks
    @Environment(InboxStore.self) private var inbox
    @State private var showsQueue = false
    @State private var showsAddGoal = false
    @State private var showsAddTask = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ContributionCard()
                        .listRowInsets(.init(top: 16, leading: 16, bottom: 16, trailing: 16))
                    
                } header: {
                    SectionHeader(title: "Contributions")
                } footer: {
                    ContributionLegend()
                }
                .daciteRows()
                .listSectionSpacing(0)   // gap from the legend to the next section; the others use 20

                if inbox.isFull {
                    Section { InboxFullRow() }
                        .daciteRows()
                }

                Section {
                    ForEach(goals.goals) { goal in
                        NavigationLink(value: goal) { GoalRow(goal: goal) }
                    }
                    if goals.goals.isEmpty {
                        FrostedPlaceholder(message: goals.errorMessage ?? "There are no goals",
                                           buttonTitle: "Add goal", action: { showsAddGoal = true }) {
                            VStack(spacing: 8) { ForEach(Goal.samples) { GoalRow(goal: $0) } }
                                .padding(16)
                        }
                        .listRowInsets(EdgeInsets())
                    }
                } header: {
                    HStack {
                        SectionHeader(title: "Goals")
                        Spacer()
                        Button { showsAddGoal = true } label: {
                            Image(systemName: "plus")
                                .font(.title3)
                                .frame(minWidth: 20, minHeight: 20, alignment: .trailing)
                                .contentShape(.rect)
                        }
                        .buttonStyle(.borderless)
                        .tint(Theme.accentText)
                        .accessibilityLabel("Add goal")
                    }
                }
                .daciteRows()

                Section {
                    ForEach(tasks.focus) { FocusRow(task: $0) }
                    if tasks.focus.isEmpty {
                        FrostedPlaceholder(message: tasks.errorMessage ?? "There are no tasks for today",
                                           buttonTitle: "Add task", action: { showsAddTask = true }) {
                            VStack(spacing: 8) { ForEach(GoalTask.samples) { FocusRow(task: $0) } }
                                .padding(16)
                        }
                        .listRowInsets(EdgeInsets())
                    }
                } header: {
                    SectionHeader(title: "Focus")
                }
                .daciteRows()
            }
            .daciteListStyle()
            .navigationTitle("Today")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                // Our own subtitle view: the system one is small and bold, too hard to read under the large title.
                // Full width + leading so it lines up under "Today" instead of floating centered.
                ToolbarItem(placement: .largeSubtitle) {
                    Text(Date.now, format: .dateTime.weekday(.wide).month(.wide).day())
                        .font(.headline)
                        .foregroundStyle(Theme.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Parked goals", systemImage: "archivebox") { showsQueue = true }
                }
            }
            .navigationDestination(for: Goal.self) { PlaceholderScreen(title: $0.title, systemImage: "scope") }
            .navigationDestination(for: GoalTask.self) { PlaceholderScreen(title: $0.title, systemImage: "checklist") }
            .navigationDestination(isPresented: $showsQueue) { PlaceholderScreen(title: "Queue", systemImage: "archivebox") }
            .navigationDestination(isPresented: $showsAddGoal) { AddGoalView() }
            .navigationDestination(isPresented: $showsAddTask) { PlaceholderScreen(title: "Add Task", systemImage: "checklist") }
            .animation(.snappy, value: inbox.isFull)
            .sensoryFeedback(.success, trigger: tasks.focusRemaining) { old, new in new < old }
        }
    }
}

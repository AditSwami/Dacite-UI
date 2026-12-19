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

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ContributionCard(goals: goals.goals)
                        .listRowInsets(.init(top: 16, leading: 16, bottom: 16, trailing: 16))
                } header: {
                    SectionHeader(title: "Contributions")
                } footer: {
                    ContributionLegend()
                }
                .daciteRows()

                if inbox.isFull {
                    Section { InboxFullRow() }
                        .daciteRows()
                }

                Section {
                    ForEach(goals.goals) { goal in
                        NavigationLink(value: goal) { GoalRow(goal: goal) }
                    }
                } header: {
                    SectionHeader(title: "Goals")
                }
                .daciteRows()

                Section {
                    ForEach(tasks.focus) { FocusRow(task: $0) }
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
            .navigationDestination(for: GoalSummary.self) { PlaceholderScreen(title: $0.title, systemImage: "scope") }
            .navigationDestination(for: FocusTask.self) { PlaceholderScreen(title: $0.title, systemImage: "checklist") }
            .navigationDestination(isPresented: $showsQueue) { PlaceholderScreen(title: "Queue", systemImage: "archivebox") }
            .animation(.snappy, value: inbox.isFull)
            .sensoryFeedback(.success, trigger: tasks.focusRemaining) { old, new in new < old }
        }
    }
}

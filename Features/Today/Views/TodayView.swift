//
//  TodayView.swift
//  Dacite-UI
//
//  The Today tab: native large-title nav bar (date as subtitle, Queue button), then contributions,
//  goals (least worked first), an inbox shortcut when it's full, and focus tasks.
//  Display only: TodayStore, ContributionStore and InboxStore decide.
//

import SwiftUI

struct TodayView: View {
    @Environment(TodayStore.self) private var today
    @Environment(InboxStore.self) private var inbox
    @State private var showsQueue = false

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

                if inbox.isFull {
                    Section { InboxFullRow() }
                        .daciteRows()
                }

                Section {
                    ForEach(today.goals) { goal in
                        NavigationLink(value: goal) { GoalRow(goal: goal) }
                    }
                } header: {
                    SectionHeader(title: "Goals")
                }
                .daciteRows()

                Section {
                    ForEach(today.focus) { FocusRow(task: $0) }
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
            .sensoryFeedback(.success, trigger: today.focusRemaining) { old, new in new < old }
        }
    }
}

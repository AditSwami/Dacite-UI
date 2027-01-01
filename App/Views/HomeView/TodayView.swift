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
    @Environment(SessionCoordinator.self) private var session
    @State private var showsAddGoal = false
    @State private var goalToEdit: Goal?
    @State private var goalToFinish: Goal?
    @State private var confirmsFinish = false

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
                    if let error = goals.actionError { MessageLabel(text: error) }
                    ForEach(goals.activeGoals) { goal in
                        GoalLink(goal: goal) { goalToEdit = goal }
                    }
                    if goals.activeGoals.isEmpty {
                        FrostedPlaceholder(message: goals.errorMessage ?? "There are no goals",
                                           buttonTitle: "Add goal", action: { showsAddGoal = true }) {
                            VStack(spacing: 8) { ForEach(Goal.samples) { GoalRow(goal: $0) } }
                                .padding(16)
                        }
                        .listRowInsets(EdgeInsets())
                    }
                } header: {
                    VStack(spacing: 8) {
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
                        if let next = session.nextGoalToFinish {
                            GoalFinishTab(title: next.goal.title, position: next.position) {
                                goalToFinish = next.goal
                                confirmsFinish = true
                            }
                            .disabled(goals.isRemoving(next.goal))
                        }
                    }
                }
                .daciteRows()

                Section {
                    if let error = tasks.removeError { MessageLabel(text: error) }
                    ForEach(tasks.focusTasks) { task in
                        GoalTaskRow(task: task, goalName: goals.shortName(for: task.gid))
                            .swipeActions {
                                // Not a destructive role: iOS would animate the row away, but it stays as deleted.
                                if tasks.canRemove(task) {
                                    Button("Delete", systemImage: "trash") { Task { await tasks.delete(task) } }
                                        .tint(Theme.bad)
                                }
                            }
                            .listRowBackground(SwipeRowBackground(
                                isFirst: task.id == tasks.focusTasks.first?.id && tasks.removeError == nil,   // the error sits above
                                isLast: task.id == tasks.focusTasks.last?.id))
                    }
                    if tasks.focusTasks.isEmpty {
                        FrostedPlaceholder(message: tasks.errorMessage ?? "There are no tasks for today 🎉") {
                            VStack(spacing: 8) { ForEach(GoalTask.samples) { GoalTaskRow(task: $0) } }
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
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 0) {
                    UndoBar()
                    if goals.defaultGoal != nil { QuickAddBar() }
                }
            }
            .refreshable { await session.loadAll() }
            .task { await session.loadMissingTasks() }   // a goal just added gets its count on returning
            .alert("Finish “\(goalToFinish?.title ?? "")”?", isPresented: $confirmsFinish, presenting: goalToFinish) { goal in
                Button("Finish Goal") { Task { await session.finishGoal(goal) } }
                Button("Cancel", role: .cancel) {}
            } message: { goal in
                if session.hasPendingTaskRemoval(for: goal) {
                    Text("Finishing ends Undo for this goal’s recent task changes.")
                }
            }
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
                    NavigationLink(value: TodayPage.queue) { Label("Queue", systemImage: "archivebox") }
                }
            }
            .navigationDestination(for: Goal.self) { GoalView(goal: $0) }
            .navigationDestination(for: GoalTask.self) { TaskView(task: $0) }
            .navigationDestination(for: TodayPage.self) { page in
                switch page {
                case .queue: QueueView()
                }
            }
            .navigationDestination(isPresented: $showsAddGoal) { AddGoalView() }
            // Here, not on the row: a destination can't be declared inside a lazy list.
            .navigationDestination(item: $goalToEdit) { EditGoalView(goal: $0) }
            .animation(.snappy, value: inbox.isFull)
            .animation(.snappy, value: tasks.focusTasks)
            .sensoryFeedback(.success, trigger: tasks.removed.count) { old, new in new > old }
        }
    }
}

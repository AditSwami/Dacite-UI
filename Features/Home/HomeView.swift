//
//  HomeView.swift
//  Dacite-UI
//
//  The "Today" screen from the v4 design: contributions, goals, inbox, focus tasks.
//

import SwiftUI

struct HomeView: View {
    @Environment(UserStore.self) private var userStore
    // UI-only for now. Once TaskStore exists, completion moves there.
    @State private var completed: Set<SampleFocusTask.ID> = []

    private let goals = HomeSampleData.goals
    private let focus = HomeSampleData.focus

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ContributionGrid(weeks: HomeSampleData.contributions)
                } header: {
                    header("Contributions", trailing: "Last 5 months")
                }
                .daciteRows()

                Section {
                    ForEach(goals) { goal in
                        NavigationLink {
                            PlaceholderScreen(title: goal.title, systemImage: "scope")
                        } label: {
                            GoalRow(goal: goal)
                        }
                    }
                } header: {
                    header("Goals")
                }
                .daciteRows()

                Section {
                    NavigationLink {
                        PlaceholderScreen(title: "Inbox", systemImage: "arrow.triangle.merge")
                    } label: {
                        HStack(spacing: 10) {
                            Circle().fill(Theme.accent).frame(width: 8, height: 8)
                            Text("\(HomeSampleData.inboxCount) suggestions to review")
                            Spacer()
                            Text("Inbox").foregroundStyle(Theme.textSecondary)
                        }
                    }
                }
                .daciteRows()

                Section {
                    ForEach(focus) { task in
                        FocusRow(task: task, isDone: completed.contains(task.id)) {
                            toggle(task)
                        }
                    }
                } header: {
                    header("Focus", trailing: focusLeft)
                }
                .daciteRows()
            }
            .listSectionSpacing(20)
            .environment(\.defaultMinListRowHeight, 44)
            .daciteListStyle()
            .navigationTitle("Today")
            .navigationSubtitle(subtitle)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    NavigationLink {
                        PlaceholderScreen(title: "Queue", systemImage: "archivebox")
                    } label: {
                        Label("Parked goals", systemImage: "archivebox")
                    }
                }
            }
            .sensoryFeedback(.success, trigger: completed.count) { old, new in new > old }
        }
    }

    private var subtitle: String {
        let date = Date.now.formatted(.dateTime.weekday(.wide).month(.abbreviated).day())
        if let name = userStore.user?.username { return "\(date) · Hi, \(name)" }
        return date
    }

    private var focusLeft: String {
        let left = focus.count - completed.count
        return left == 0 ? "All done" : "\(left) left"
    }

    private func toggle(_ task: SampleFocusTask) {
        withAnimation(.snappy) {
            if completed.contains(task.id) { completed.remove(task.id) } else { completed.insert(task.id) }
        }
    }

    private func header(_ title: String, trailing: String? = nil) -> some View {
        HStack {
            Text(title).font(.footnote.weight(.semibold)).foregroundStyle(Theme.textPrimary)
            Spacer()
            if let trailing {
                Text(trailing).font(.footnote).foregroundStyle(Theme.textSecondary).monospacedDigit()
            }
        }
        .textCase(nil)
    }
}

private struct GoalRow: View {
    let goal: SampleGoal

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(goal.title).font(.subheadline.weight(.semibold))
                Spacer()
                Text("\(goal.done)/\(goal.total)")
                    .font(.footnote).monospacedDigit()
                    .foregroundStyle(Theme.textSecondary)
            }
            // Progress is data, not an action, so it's white, never accent.
            ProgressView(value: goal.progress)
                .tint(Theme.textPrimary)
            HStack(spacing: 6) {
                Text(goal.due)
                Text("·").accessibilityHidden(true)
                Text(goal.pace)
                Image(systemName: goal.onPace ? "checkmark" : "xmark")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(goal.onPace ? Theme.good : Theme.bad)
                    .accessibilityLabel(goal.onPace ? "On pace" : "Behind pace")
            }
            .font(.footnote)
            .foregroundStyle(Theme.textSecondary)
        }
        .padding(.vertical, 4)
    }
}

private struct FocusRow: View {
    let task: SampleFocusTask
    let isDone: Bool
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onToggle) {
                Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .symbolRenderingMode(.palette)   // white tick on an accent circle, as in the design
                    .foregroundStyle(isDone ? Theme.onAccent : (task.overdue ? Theme.bad : Theme.textTertiary),
                                     isDone ? Theme.accent : (task.overdue ? Theme.bad : Theme.textTertiary))
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: 28, height: 44)
            }
            .buttonStyle(.borderless)   // .borderless keeps its own tap inside a row with a NavigationLink
            .accessibilityLabel(isDone ? "Mark not done: \(task.title)" : "Mark done: \(task.title)")

            NavigationLink {
                PlaceholderScreen(title: task.title, systemImage: "checklist")
            } label: {
                VStack(alignment: .leading, spacing: 2) {
                    Text(task.title)
                        .font(.subheadline)
                        .strikethrough(isDone)
                        .foregroundStyle(isDone ? Theme.textSecondary : Theme.textPrimary)
                    Text("\(task.goal) · \(Text(isDone ? "Done" : task.due).foregroundStyle(task.overdue && !isDone ? Theme.bad : Theme.textSecondary))")
                        .font(.footnote)
                        .foregroundStyle(Theme.textSecondary)
                        .lineLimit(1)
                }
            }
        }
    }
}

/// Stand-in for screens that aren't built yet.
struct PlaceholderScreen: View {
    let title: String
    let systemImage: String

    var body: some View {
        ContentUnavailableView(title, systemImage: systemImage, description: Text("This screen isn’t built yet."))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.background)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
    }
}

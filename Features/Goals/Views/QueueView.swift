//
//  QueueView.swift
//  Dacite-UI
//
//  The queued goals, listed like the Inbox, with a search bar. Tapping one opens its goal page; Start
//  makes it active after asking. Display only: GoalStore decides what's shown and what can start.
//

import SwiftUI

struct QueueView: View {
    @Environment(GoalStore.self) private var goals
    @Environment(SessionCoordinator.self) private var session
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var searchText = ""
    @State private var goalToStart: Goal?
    @State private var confirmsStart = false

    private var shown: [Goal] { goals.queued(matching: searchText) }

    var body: some View {
        List {
            Section {
                if let error = goals.startError { MessageLabel(text: error) }
                if goals.isFull && goals.hasQueued {
                    MessageLabel(text: "Finish a goal before starting another.", kind: .hint)
                        .font(.footnote)
                }
                ForEach(shown) { goal in
                    NavigationLink(value: goal) {
                        PreviewRow(title: goal.title, description: goal.description) {
                            // At the largest text sizes Start goes under the date, so the date isn't cut short.
                            let layout = typeSize.isAccessibilitySize
                                ? AnyLayout(VStackLayout(alignment: .leading)) : AnyLayout(HStackLayout())
                            layout {
                                InfoTile(systemImage: "calendar", text: DueDateText.string(for: goal.deadline))
                                if !goals.isFull {
                                    // A styled button keeps its own taps; the rest of the row still opens the goal.
                                    Button("Start") {
                                        goalToStart = goal
                                        confirmsStart = true
                                    }
                                    .buttonStyle(.glass)
                                    .controlSize(.small)
                                    .disabled(!goals.canStart(goal))
                                    .accessibilityLabel("Start \(goal.title)")
                                    .frame(maxWidth: .infinity, alignment: .trailing)
                                }
                            }
                        }
                    }
                    .navigationLinkIndicatorVisibility(.hidden)   // the row has its own chevron
                }
            }
            .listRowBackground(Theme.background)
        }
        .listStyle(.plain)
        .daciteListStyle()
        .refreshable { await goals.getAll() }
        .overlay { emptyState }
        .onAppear(perform: goals.clearStartError)
        .alert("Start “\(goalToStart?.title ?? "")”?", isPresented: $confirmsStart, presenting: goalToStart) { goal in
            Button("Start Goal") { Task { await session.startGoal(goal) } }
            Button("Cancel", role: .cancel) {}
        }
        .navigationTitle("Queue")
        .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always),
                    prompt: "Search queued goals")
    }

    @ViewBuilder private var emptyState: some View {
        if !goals.hasQueued {
            if goals.hasLoaded {
                ContentUnavailableView("No queued goals", systemImage: "archivebox",
                                       description: Text("Goals you add to the queue will show up here."))
            } else if let error = goals.errorMessage {
                ContentUnavailableView(error, systemImage: "exclamationmark.triangle")
            } else {
                ProgressView()
            }
        } else if shown.isEmpty {
            ContentUnavailableView.search(text: searchText)
        }
    }
}

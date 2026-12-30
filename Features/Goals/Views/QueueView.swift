//
//  QueueView.swift
//  Dacite-UI
//
//  The queued goals, listed like the Inbox, with a search bar. Tapping one opens its goal page.
//  Display only: GoalStore decides what's shown.
//

import SwiftUI

struct QueueView: View {
    @Environment(GoalStore.self) private var goals
    @State private var searchText = ""

    private var shown: [Goal] { goals.queued(matching: searchText) }

    var body: some View {
        List {
            Section {
                ForEach(shown) { goal in
                    NavigationLink(value: goal) {
                        PreviewRow(title: goal.title, description: goal.description) {
                            InfoTile(systemImage: "calendar", text: DueDateText.string(for: goal.deadline))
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

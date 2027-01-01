//
//  InboxView.swift
//  Dacite-UI
//
//  Suggested tasks, at most InboxStore.capacity at a time. Native List selection, like Mail:
//  Select shows a checkbox on each message, Select All picks them all, and the bottom bar
//  acts on the selection. Holding a row starts selecting with it; swiping right accepts it or marks it read
//  or unread, and swiping left deletes it.
//  Review opens the suggestions one card at a time (CardDeckView).
//  Rows run edge to edge with thin dividers. A search bar and goal tabs narrow the list.
//  Display only: InboxStore decides what's shown and what happens; SessionCoordinator accepts and counts the clashes.
//

import SwiftUI

struct InboxView: View {
    @Environment(InboxStore.self) private var inbox
    @Environment(GoalStore.self) private var goals
    @Environment(SessionCoordinator.self) private var session
    // Selection is UI state: which rows are checked right now.
    @State private var selection = Set<InboxItem.ID>()
    @State private var editMode: EditMode = .inactive
    // The full-screen review, and what's been sent or put off there.
    @State private var isReviewing = false
    @State private var deck = SwipeDeck()

    private var isSelecting: Bool { editMode.isEditing }
    private var allSelected: Bool { !inbox.shown.isEmpty && selection.count == inbox.shown.count }

    var body: some View {
        @Bindable var inbox = inbox
        NavigationStack {
            List(selection: $selection) {
                Section {
                    ForEach(inbox.shown) { item in
                        // Value-based link: in Select mode the row is selected instead of opened.
                        NavigationLink(value: item) {
                            InboxRow(item: item, goalName: goals.shortName(for: item.gid),
                                     clashes: session.clashCount(for: item))
                        }
                        .navigationLinkIndicatorVisibility(.hidden)   // the row has its own chevron, next to the date
                        // Holding works on the row's blank parts and margins too, not just on its text.
                        .contentShape(.rect.inset(by: -20))
                        // Simultaneous, so a normal tap still opens the row.
                        .simultaneousGesture(LongPressGesture().onEnded { _ in startSelecting(with: item) },
                                             isEnabled: !isSelecting)
                        .swipeActions(edge: .leading) {
                            // First, so a full swipe accepts.
                            Button("Accept", systemImage: "checkmark") {
                                Task { await session.acceptSuggestions([item.id]) }
                            }
                            .tint(Theme.accent)
                            if item.isUnread {
                                Button("Read", systemImage: "envelope.open") { Task { await inbox.markRead(item) } }
                                    .tint(Theme.raised)
                            } else {
                                Button("Unread", systemImage: "envelope.badge") { Task { await inbox.markUnread(item) } }
                                    .tint(Theme.raised)
                            }
                        }
                        // No full swipe: deleting can't be undone. Not a destructive role: iOS would animate the row
                        // away before the server confirms.
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button("Delete", systemImage: "trash") { Task { _ = await inbox.dismiss(item) } }
                                .tint(Theme.bad)
                        }
                    }
                } header: {
                    GoalTabs(selection: $inbox.goalFilter)
                }
                .listRowBackground(Theme.background)   // like Mail: rows sit on the page, not in a card
            }
            .listStyle(.plain)
            .environment(\.editMode, $editMode)
            .daciteListStyle()
            .refreshable { await session.reloadInbox() }
            .overlay {
                if inbox.isEmpty && inbox.actionError == nil {
                    ContentUnavailableView("Inbox Zero", systemImage: "tray",
                                           description: Text("New suggestions will show up here."))
                } else if !inbox.isEmpty && inbox.shown.isEmpty {
                    ContentUnavailableView("No Matches", systemImage: "magnifyingglass")
                }
            }
            .safeAreaInset(edge: .top) {
                if let error = inbox.actionError {
                    MessageLabel(text: error)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Theme.background)
                }
            }
            .navigationTitle("Inbox")
            .searchable(text: $inbox.searchText, placement: .navigationBarDrawer(displayMode: .always),
                        prompt: "Search suggestions")
            .toolbar { toolbar }
            .toolbar(isSelecting ? .visible : .hidden, for: .bottomBar)
            .toolbar(isSelecting ? .hidden : .visible, for: .tabBar)   // like Mail: actions replace the tab bar
            .navigationDestination(for: InboxItem.self) { InboxItemView(item: $0) }
            .animation(.snappy, value: inbox.shown)
            .onChange(of: inbox.shown.map(\.id)) { _, ids in
                selection.formIntersection(ids)
            }
            .sensoryFeedback(.selection, trigger: selection)
            .fullScreenCover(isPresented: $isReviewing) { CardDeckView(deck: $deck) }
        }
    }

    @ToolbarContentBuilder private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button(isSelecting ? "Done" : "Select") { setSelecting(!isSelecting) }
                .fontWeight(isSelecting ? .semibold : .regular)
                .disabled(!isSelecting && inbox.shown.isEmpty)
        }
        if !isSelecting {
            ToolbarItem(placement: .topBarLeading) {
                Button("Review") { isReviewing = true }
                    .disabled(inbox.isEmpty)
            }
        }
        if isSelecting {
            ToolbarItem(placement: .topBarLeading) {
                Button(allSelected ? "Deselect All" : "Select All") {
                    selection = allSelected ? [] : Set(inbox.shown.map(\.id))
                }
                .disabled(inbox.shown.isEmpty)
            }
            ToolbarItem(placement: .bottomBar) {
                Button("Dismiss", role: .destructive) { Task { await act(inbox.dismiss) } }
                    .disabled(selection.isEmpty)
            }
            ToolbarSpacer(placement: .bottomBar)
            ToolbarItem(placement: .status) {
                Text(selection.isEmpty ? "Select Items" : "\(selection.count) Selected")
                    .font(.subheadline)
                    .monospacedDigit()
            }
            ToolbarSpacer(placement: .bottomBar)
            ToolbarItem(placement: .bottomBar) {
                Button("Accept") { Task { await act(session.acceptSuggestions) } }
                    .fontWeight(.semibold)
                    .disabled(selection.isEmpty)
            }
        }
    }

    private func setSelecting(_ on: Bool) {
        withAnimation { editMode = on ? .active : .inactive }
        if !on { selection.removeAll() }
    }

    /// Press and hold: turns on Select mode with that row already checked.
    private func startSelecting(with item: InboxItem) {
        setSelecting(true)
        selection = [item.id]
    }

    private func act(_ action: (Set<InboxItem.ID>) async -> Void) async {
        let selected = selection.intersection(inbox.shown.map(\.id))
        guard !selected.isEmpty else { return }
        await action(selected)
        selection.removeAll()
        if inbox.isEmpty { setSelecting(false) }
    }
}

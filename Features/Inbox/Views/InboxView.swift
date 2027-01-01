//
//  InboxView.swift
//  Dacite-UI
//
//  Suggested tasks, at most InboxStore.capacity at a time. Native List selection, like Mail:
//  Select shows a checkbox on each message, Select All picks them all, and the bottom bar
//  acts on the selection. Holding a row starts selecting with it; swiping right accepts it or marks it read
//  or unread, and swiping left deletes it.
//  The first suggestion sits above the rows as the Up next card (UpNextCard).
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
    // What's been sent to the server or put off from the Up next card.
    @State private var deck = SwipeDeck()
    /// The suggestion opened from the Up next card.
    @State private var opened: InboxItem?
    /// Counts suggestions the server didn't take, for the haptic.
    @State private var failures = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var isSelecting: Bool { editMode.isEditing }
    private var allSelected: Bool { !inbox.shown.isEmpty && selection.count == inbox.shown.count }

    var body: some View {
        @Bindable var inbox = inbox
        // No card while selecting or searching: the list then holds everything.
        let upNext = isSelecting || !inbox.searchText.isEmpty ? nil : deck.next(inbox.shown)
        NavigationStack {
            List(selection: $selection) {
                Section {
                    if let upNext {
                        upNextRow(upNext)
                    }
                    ForEach(deck.waiting(inbox.shown).filter { $0.id != upNext?.id }) { item in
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
                                choose(.accept, for: item)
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
                            Button("Delete", systemImage: "trash") { choose(.dismiss, for: item) }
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
                if inbox.isEmpty {
                    ContentUnavailableView("Inbox Zero", systemImage: "tray",
                                           description: Text("New suggestions will show up here."))
                } else if inbox.shown.isEmpty {
                    ContentUnavailableView.search(text: inbox.searchText)
                }
            }
            .navigationTitle("Inbox")
            .searchable(text: $inbox.searchText, placement: .navigationBarDrawer(displayMode: .always),
                        prompt: "Search suggestions")
            .toolbar { toolbar }
            .toolbar(isSelecting ? .visible : .hidden, for: .bottomBar)
            .toolbar(isSelecting ? .hidden : .visible, for: .tabBar)   // like Mail: actions replace the tab bar
            .navigationDestination(for: InboxItem.self) { InboxItemView(item: $0) }
            .navigationDestination(item: $opened) { InboxItemView(item: $0) }
            .animation(.snappy, value: inbox.shown)
            .sensoryFeedback(.selection, trigger: selection)
            .sensoryFeedback(.error, trigger: failures)
            .animation(animation, value: upNext?.id)
        }
    }

    private func upNextRow(_ item: InboxItem) -> some View {
        // Not a NavigationLink: one around the card's own buttons opened the page twice.
        UpNextCard(item: item, goalName: goals.shortName(for: item.gid),
                   onLater: { withAnimation(animation) { deck.postpone(item.id) } },
                   onAccept: { choose(.accept, for: item) })
        .contentShape(.rect)
        .onTapGesture { opened = item }
        .accessibilityAction(named: "Open") { opened = item }
        .listRowSeparator(.hidden)
        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 12, trailing: 16))
        .swipeActions(edge: .leading) {
            Button("Accept", systemImage: "checkmark") { choose(.accept, for: item) }
                .tint(Theme.accent)
        }
        // Only reveals the button: deleting can't be undone.
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button("Dismiss", systemImage: "xmark") { choose(.dismiss, for: item) }
                .tint(Theme.bad)
        }
        .id("upNext \(item.id)")   // a new row for each suggestion, apart from its row in the list
    }

    private var animation: Animation? { reduceMotion ? nil : .snappy }

    /// The suggestion leaves at once, and shows again if the server didn't take it.
    private func choose(_ choice: SwipeChoice, for item: InboxItem) {
        guard withAnimation(animation, { deck.send(item.id, choice) }) else { return }
        Task {
            if choice == .accept {
                await session.acceptSuggestions([item.id])
            } else {
                _ = await inbox.dismiss(item)
            }
            if inbox.visible.contains(where: { $0.id == item.id }) { failures += 1 }
            withAnimation(animation) { deck.finish(item.id) }
        }
    }

    @ToolbarContentBuilder private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button(isSelecting ? "Done" : "Select") { setSelecting(!isSelecting) }
                .fontWeight(isSelecting ? .semibold : .regular)
                .disabled(inbox.isEmpty)
        }
        if isSelecting {
            ToolbarItem(placement: .topBarLeading) {
                Button(allSelected ? "Deselect All" : "Select All") {
                    selection = allSelected ? [] : Set(inbox.shown.map(\.id))
                }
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
        await action(selection)
        selection.removeAll()
        if inbox.isEmpty { setSelecting(false) }
    }
}

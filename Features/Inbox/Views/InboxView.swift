//
//  InboxView.swift
//  Dacite-UI
//
//  Suggested tasks, at most InboxStore.capacity at a time. Native List selection, like Mail:
//  Select shows a checkbox on each message, Select All picks them all, and the bottom bar
//  acts on the selection. A search bar and goal tabs narrow the list.
//  Display only: InboxStore decides what's shown and what happens.
//

import SwiftUI

struct InboxView: View {
    @Environment(InboxStore.self) private var inbox
    // Selection is UI state: which rows are checked right now.
    @State private var selection = Set<InboxItem.ID>()
    @State private var editMode: EditMode = .inactive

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
                            InboxRow(item: item, clashes: inbox.clashCount(for: item))
                        }
                    }
                } header: {
                    GoalTabs(goals: inbox.goalNames, selection: $inbox.goalFilter)
                } 
                .daciteRows()
            }
            .environment(\.editMode, $editMode)
            .daciteListStyle()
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
            .navigationDestination(for: InboxItem.self) { PlaceholderScreen(title: $0.title, systemImage: "tray") }
            .animation(.snappy, value: inbox.shown)
            .sensoryFeedback(.selection, trigger: selection)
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
                Button("Dismiss", role: .destructive) { act(inbox.dismiss) }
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
                Button("Accept") { act(inbox.accept) }
                    .fontWeight(.semibold)
                    .disabled(selection.isEmpty)
            }
        }
    }

    private func setSelecting(_ on: Bool) {
        withAnimation { editMode = on ? .active : .inactive }
        if !on { selection.removeAll() }
    }

    private func act(_ action: (Set<InboxItem.ID>) -> Void) {
        withAnimation { action(selection) }
        selection.removeAll()
        if inbox.isEmpty { setSelecting(false) }
    }
}

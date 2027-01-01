//
//  CardDeckView.swift
//  Dacite-UI
//
//  Full-screen review of the inbox, one card at a time. Display only: InboxStore and SessionCoordinator
//  do the accepting and dismissing; SwipeDeck holds the order for this visit.
//

import SwiftUI

struct CardDeckView: View {
    @Environment(InboxStore.self) private var inbox
    @Environment(GoalStore.self) private var goals
    @Environment(SessionCoordinator.self) private var session
    @Environment(\.dismiss) private var close
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Owned by InboxView, so closing and reopening can't send a suggestion twice.
    @Binding var deck: SwipeDeck
    /// Counts suggestions the server didn't take, for the haptic.
    @State private var failures = 0

    var body: some View {
        let waiting = deck.waiting(inbox.visible)
        NavigationStack {
            VStack(spacing: 24) {
                ZStack {
                    ForEach(deck.ordered(inbox.visible)) { item in
                        let sent = deck.choice(for: item.id)
                        let depth = waiting.firstIndex { $0.id == item.id } ?? 0
                        DeckCard(item: item, goalName: goals.shortName(for: item.gid), depth: depth, sent: sent) {
                            choose($0, for: item)
                        }
                        .zIndex(sent == nil ? Double(-depth) : 1)
                    }
                    if inbox.isEmpty && inbox.actionError == nil {
                        ContentUnavailableView("Inbox Zero", systemImage: "tray",
                                               description: Text("New suggestions will show up here."))
                    }
                }
                .padding(.bottom, 40)   // room for the cards peeking out
                if let error = inbox.actionError {
                    MessageLabel(text: error)
                }
                if let top = waiting.first {
                    DeckButtons { choose($0, for: top) }
                }
            }
            .padding()
            .background(Theme.background)
            .navigationTitle(waiting.isEmpty ? "" : "\(waiting.count) left")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { close() }
                }
            }
            .onAppear(perform: inbox.clearActionError)
            .onDisappear(perform: inbox.clearActionError)
            .sensoryFeedback(.error, trigger: failures)
        }
    }

    private var animation: Animation? { reduceMotion ? nil : .spring(duration: 0.35) }

    private func choose(_ choice: SwipeChoice, for item: InboxItem) {
        if choice == .later {
            withAnimation(animation) { deck.postpone(item.id) }
            return
        }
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
}

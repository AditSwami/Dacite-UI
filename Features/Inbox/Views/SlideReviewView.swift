//
//  SlideReviewView.swift
//  Dacite-UI
//
//  Full-screen review of the inbox, one suggestion per page. Scrolling past one leaves it for later; the
//  slide control at the bottom accepts or dismisses the one showing. Display only: InboxStore and
//  SessionCoordinator do the work.
//

import SwiftUI

struct SlideReviewView: View {
    @Environment(InboxStore.self) private var inbox
    @Environment(GoalStore.self) private var goals
    @Environment(SessionCoordinator.self) private var session
    @Environment(\.dismiss) private var close
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Owned by InboxView, so closing and reopening can't send a suggestion twice.
    @Binding var deck: SwipeDeck
    /// The page showing; nil until the first scroll.
    @State private var current: InboxItem.ID?
    /// Counts suggestions the server didn't take, for the haptic.
    @State private var failures = 0

    var body: some View {
        let cards = deck.waiting(inbox.visible)
        NavigationStack {
            VStack(spacing: 16) {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(cards) { item in
                            SuggestionCard(item: item, goalName: goals.shortName(for: item.gid))
                                .padding(.horizontal)
                                .padding(.vertical, 8)
                                .containerRelativeFrame(.vertical)
                        }
                    }
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.paging)
                .scrollPosition(id: $current)
                .scrollIndicators(.hidden)
                .clipped()   // stops at the navigation bar, so each page is exactly one screen of this
                .overlay {
                    if cards.isEmpty {
                        ContentUnavailableView("Inbox Zero", systemImage: "tray",
                                               description: Text("New suggestions will show up here."))
                    }
                }
                if let showing = cards.first(where: { $0.id == current }) ?? cards.first {
                    Text("Swipe up for later")
                        .font(.footnote)
                        .foregroundStyle(Theme.textSecondary)
                    SlideToDecide { choose($0, for: showing, among: cards) }
                        .padding([.horizontal, .bottom])
                }
            }
            .background(Theme.background)
            .navigationTitle(cards.isEmpty ? "" : "\(cards.count) left")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { close() }
                }
            }
            .sensoryFeedback(.error, trigger: failures)
        }
    }

    private var animation: Animation? { reduceMotion ? nil : .snappy }

    private func choose(_ choice: SwipeChoice, for item: InboxItem, among cards: [InboxItem]) {
        // The page to show next: the one after, or the one before on the last page.
        let index = cards.firstIndex { $0.id == item.id } ?? 0
        let next = cards.dropFirst(index + 1).first ?? cards.prefix(index).last
        let sent = withAnimation(animation) {
            guard deck.send(item.id, choice) else { return false }
            current = next?.id
            return true
        }
        guard sent else { return }
        Task {
            if choice == .accept {
                await session.acceptSuggestions([item.id])
            } else {
                _ = await inbox.dismiss(item)
            }
            let failed = inbox.visible.contains { $0.id == item.id }
            withAnimation(animation) {
                deck.finish(item.id)
                if failed { current = item.id }   // back to the one the server didn't take
            }
            if failed { failures += 1 }
        }
    }
}

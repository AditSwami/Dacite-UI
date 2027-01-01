//
//  GoalLink.swift
//  Dacite-UI
//
//  One active goal on Today, with separate buttons for opening and finishing it.
//

import SwiftUI

struct GoalLink: View {
    @Environment(GoalStore.self) private var store
    @Environment(SessionCoordinator.self) private var session
    @Environment(\.pixelLength) private var pixelLength
    let goal: Goal
    let onEdit: () -> Void
    @State private var confirmsDelete = false
    @State private var confirmsFinish = false
    private let cardRadius: CGFloat = 16

    var body: some View {
        VStack(spacing: 0) {
            if store.showsFinishTab(for: goal, counts: session.taskCounts(for: goal)) {
                Button { confirmsFinish = true } label: {
                    Text("Goal complete. Tap to finish")
                        .font(.footnote.weight(.semibold))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .foregroundStyle(Theme.textSecondary)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 5)
                        .frame(maxWidth: .infinity)
                        .background(Theme.surface, in: UnevenRoundedRectangle(topLeadingRadius: 7, topTrailingRadius: 7))
                        .overlay(alignment: .bottom) {
                            Rectangle().fill(Theme.line).frame(height: pixelLength)
                        }
                        .contentShape(.rect)
                }
                .buttonStyle(.borderless)
                .disabled(store.isRemoving(goal))
                .padding(.horizontal, cardRadius)
            }
            NavigationLink(value: goal) {
                HStack(spacing: 12) {
                    GoalRow(goal: goal)
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Theme.textTertiary)
                        .accessibilityHidden(true)
                }
                .padding(12)
                .background(Theme.surface, in: .rect(cornerRadius: cardRadius))
                .contentShape(.rect(cornerRadius: cardRadius))
            }
            .buttonStyle(.plain)
            .navigationLinkIndicatorVisibility(.hidden)
            .contextMenu {
                Button("Edit", systemImage: "pencil", action: onEdit)
                Button("Delete", systemImage: "trash", role: .destructive) { confirmsDelete = true }
            }
        }
        .listRowInsets(.init(top: 4, leading: 0, bottom: 4, trailing: 0))
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
        .confirmationDialog("Delete “\(goal.title)”?", isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button("Delete Goal", role: .destructive) { Task { await session.deleteGoal(goal) } }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This also deletes its tasks and inbox suggestions, and can’t be undone.")
        }
        .alert("Finish “\(goal.title)”?", isPresented: $confirmsFinish) {
            Button("Finish Goal") { Task { await session.finishGoal(goal) } }
            Button("Cancel", role: .cancel) {}
        } message: {
            if session.hasPendingTaskRemoval(for: goal) {
                Text("Finishing ends Undo for this goal’s recent task changes.")
            }
        }
    }
}

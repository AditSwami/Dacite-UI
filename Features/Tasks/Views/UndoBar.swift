//
//  UndoBar.swift
//  Dacite-UI
//
//  Floats above the tab bar, and above QuickAddBar where there is one, after a task is completed or deleted, with a button that puts it back.
//

import SwiftUI

struct UndoBar: View {
    @Environment(TaskStore.self) private var store
    @Environment(SessionCoordinator.self) private var session

    var body: some View {
        ZStack {
            if let removed = store.undoable {
                HStack(spacing: 12) {
                    Text("\(removed.removal == .complete ? "Completed" : "Deleted") “\(removed.task.title)”")
                        .foregroundStyle(Theme.textPrimary)
                        .lineLimit(1)
                    Spacer(minLength: 0)
                    Button("Undo") { Task { await session.undoTask(removed.task) } }
                        .font(.headline)
                        .tint(Theme.accentText)
                        .frame(minHeight: 44)
                        .accessibilityLabel("Undo: \(removed.task.title)")
                }
                .font(.subheadline)
                .padding(.horizontal, 18)
                .glassEffect(.regular, in: .capsule)
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.snappy, value: store.undoable)
    }
}

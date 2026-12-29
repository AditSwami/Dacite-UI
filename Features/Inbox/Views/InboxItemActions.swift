//
//  InboxItemActions.swift
//  Dacite-UI
//
//  The buttons under a suggestion: Accept, Save Changes and Dismiss. InboxStore says whether there is
//  anything to save; a button that can't be used is grey.
//

import SwiftUI

struct InboxItemActions: View {
    @Environment(InboxStore.self) private var inbox
    @Environment(SessionCoordinator.self) private var session
    let item: InboxItem
    let form: TaskForm
    /// Called once the suggestion has left the inbox.
    let onRemoved: () -> Void

    var body: some View {
        let canUpdate = inbox.canUpdate(item, with: form)
        VStack(spacing: 12) {
            Button("Accept") {
                Task { if await session.acceptSuggestion(item, with: form) { onRemoved() } }
            }
            .buttonStyle(.primary)
            Button("Save Changes") {
                Task { await inbox.update(item, with: form) }
            }
            .buttonStyle(.primary(tint: canUpdate ? Theme.accent : Theme.textTertiary))
            .disabled(!canUpdate)
            Button("Dismiss") {
                Task { if await inbox.dismiss(item) { onRemoved() } }
            }
            .buttonStyle(.primary(tint: Theme.bad, textColor: Theme.onBad))
        }
    }
}

//
//  GoalFormActions.swift
//  Dacite-UI
//
//  The buttons under the Add Goal form: Save, Add to Queue and Replace Goal. GoalStore says which
//  ones can be tapped; the others are grey.
//

import SwiftUI

struct GoalFormActions: View {
    @Environment(GoalStore.self) private var store
    @State private var showsReplacement = false
    let form: GoalForm
    /// Called once the server accepts the goal.
    let onSaved: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            saveButton("Save", isEnabled: store.canSave(form)) { await store.create(form, as: .active) }
            saveButton("Add to Queue", isEnabled: store.canQueue(form)) { await store.create(form, as: .queued) }
            button("Replace Goal", tint: Theme.bad, textColor: Theme.onBad, isEnabled: store.canReplace(with: form)) {
                showsReplacement = true
            }
        }
        .alert("Which goal goes back to the queue?", isPresented: $showsReplacement) {
            ForEach(store.replaceableGoals) { goal in
                Button(goal.title) {
                    Task { if await store.replaceGoal(goal, with: form) { onSaved() } }
                }
            }
            Button("Cancel", role: .cancel) {}
        }
    }

    private func saveButton(_ title: String, isEnabled: Bool, action: @escaping () async -> Bool) -> some View {
        button(title, isEnabled: isEnabled) {
            Task { if await action() { onSaved() } }
        }
    }

    private func button(_ title: String, tint: Color = Theme.accent, textColor: Color = Theme.onAccent,
                        isEnabled: Bool, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
        .buttonStyle(.primary(tint: isEnabled ? tint : Theme.textTertiary,
                              textColor: isEnabled ? textColor : Theme.onAccent))
        .disabled(!isEnabled)
    }
}

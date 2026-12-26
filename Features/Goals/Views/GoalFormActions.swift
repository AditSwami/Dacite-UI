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
    let form: GoalForm
    /// Called once the server accepts the goal.
    let onSaved: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            button("Save", isEnabled: store.canSave(form)) { await store.create(form, as: .active) }
            button("Add to Queue", isEnabled: store.canQueue(form)) { await store.create(form, as: .queued) }
            button("Replace Goal", tint: Theme.bad, textColor: Theme.onBad, isEnabled: store.canReplace(with: form)) {
                await store.replaceGoal(with: form)
            }
        }
    }

    private func button(_ title: String, tint: Color = Theme.accent, textColor: Color = Theme.onAccent,
                        isEnabled: Bool, action: @escaping () async -> Bool) -> some View {
        Button(title) {
            Task { if await action() { onSaved() } }
        }
        .buttonStyle(.primary(tint: isEnabled ? tint : Theme.textTertiary,
                              textColor: isEnabled ? textColor : Theme.onAccent))
        .disabled(!isEnabled)
    }
}

//
//  EditGoalView.swift
//  Dacite-UI
//
//  Change a goal's title, description and due date, opened from its page and laid out like AddGoalView.
//  Closes once the server accepts the changes.
//

import SwiftUI

struct EditGoalView: View {
    @Environment(GoalStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    private let goal: Goal
    @State private var form: GoalForm

    init(goal: Goal) {
        self.goal = goal
        _form = State(initialValue: GoalForm(goal: goal))
    }

    var body: some View {
        Form {
            GoalFormFields(form: form)

            Section {
                DatePicker("Due date", selection: $form.deadline, displayedComponents: .date)
            } footer: {
                if let error = store.saveError {
                    MessageLabel(text: error)
                } else if let hint = form.validationHint {
                    MessageLabel(text: hint, kind: .hint)
                }
            }
            .daciteRows()

            Section {
                Button("Save") {
                    Task { if await store.update(goal, with: form) { dismiss() } }
                }
                .buttonStyle(.primary(tint: store.canUpdate(with: form) ? Theme.accent : Theme.textTertiary))
                .disabled(!store.canUpdate(with: form))
                // The vertical inset keeps the row's rounded corners from clipping the button.
                .listRowInsets(EdgeInsets(top: 20, leading: 0, bottom: 20, trailing: 0))
            }
            .listRowBackground(Color.clear)
        }
        .daciteListStyle()
        .navigationTitle("Edit Goal")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: store.clearSaveError)
    }
}

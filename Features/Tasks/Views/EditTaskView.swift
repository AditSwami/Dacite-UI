//
//  EditTaskView.swift
//  Dacite-UI
//
//  Change a task's title, description and due date, opened from its page and laid out like AddTaskView.
//  Closes once the server accepts the changes.
//

import SwiftUI

struct EditTaskView: View {
    @Environment(TaskStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    private let task: GoalTask
    @State private var form: TaskForm

    init(task: GoalTask) {
        self.task = task
        _form = State(initialValue: TaskForm(task: task))
    }

    var body: some View {
        Form {
            TaskFormFields(form: form)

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
                    Task { if await store.update(task, with: form) { dismiss() } }
                }
                .buttonStyle(.primary(tint: store.canSave(form) ? Theme.accent : Theme.textTertiary))
                .disabled(!store.canSave(form))
                // The vertical inset keeps the row's rounded corners from clipping the button.
                .listRowInsets(EdgeInsets(top: 20, leading: 0, bottom: 20, trailing: 0))
            }
            .listRowBackground(Color.clear)
        }
        .daciteListStyle()
        .navigationTitle("Edit Task")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: store.clearSaveError)
    }
}

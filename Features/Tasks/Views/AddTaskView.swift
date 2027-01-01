//
//  AddTaskView.swift
//  Dacite-UI
//
//  Add a task: title, description, due date and the goal it's for, laid out like AddGoalView,
//  then the other tasks due the same day.
//  Closes once the server accepts the task.
//

import SwiftUI

struct AddTaskView: View {
    @Environment(TaskStore.self) private var store
    @Environment(GoalStore.self) private var goals
    @Environment(\.dismiss) private var dismiss
    @State private var form: TaskForm

    /// Pass a goal to start with it picked.
    init(goal: Goal? = nil) {
        _form = State(initialValue: TaskForm(goalID: goal?.id))
    }

    var body: some View {
        Form {
            TaskFormFields(form: form, autofocus: true)

            Section {
                DatePicker("Due date", selection: $form.deadline, displayedComponents: .date)
                Picker("Goal", selection: $form.goalID) {
                    Text("Choose a goal").tag(Goal.ID?.none)
                    ForEach(goals.taskDestinations) { Text($0.title).tag(Goal.ID?.some($0.id)) }
                }
            } footer: {
                if let error = store.saveError {
                    MessageLabel(text: error)
                } else if let hint = form.validationHint {
                    MessageLabel(text: hint, kind: .hint)
                }
            }
            .daciteRows()

            Section {
                SameDayTasks(day: form.deadline)
            } header: {
                SectionHeader(title: "Same day")
            }
            .daciteRows()

            Section {
                Button("Save") {
                    Task { if await store.create(form) { dismiss() } }
                }
                .buttonStyle(.primary(tint: store.canSave(form) ? Theme.accent : Theme.textTertiary))
                .disabled(!store.canSave(form) || goals.taskDestination(form.goalID) == nil)
                // The vertical inset keeps the row's rounded corners from clipping the button.
                .listRowInsets(EdgeInsets(top: 20, leading: 0, bottom: 20, trailing: 0))
            }
            .listRowBackground(Color.clear)
        }
        .daciteListStyle()
        .navigationTitle("Add Task")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: store.clearSaveError)
    }
}

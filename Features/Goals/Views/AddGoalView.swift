//
//  AddGoalView.swift
//  Dacite-UI
//
//  Add a goal: title, description and due date, with the actions (GoalFormActions) below.
//  Closes once the server accepts the goal.
//

import SwiftUI

struct AddGoalView: View {
    @Environment(GoalStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var form = GoalForm()
    @FocusState private var isTitleFocused: Bool

    var body: some View {
        Form {
            Section {
                TextField("What do you want to achieve?", text: $form.title)
                    .accessibilityLabel("Title")
                    .focused($isTitleFocused)
                    .onAppear { isTitleFocused = true }
            } header: {
                SectionHeader(title: "Title")
            }
            .daciteRows()

            Section {
                TextField("What does finishing it look like?", text: $form.description, axis: .vertical)
                    .lineLimit(4...8)
                    .accessibilityLabel("Description")
            } header: {
                SectionHeader(title: "Description")
            }
            .daciteRows()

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
                GoalFormActions(form: form) { dismiss() }
                    // The vertical inset keeps the row's rounded corners from clipping the buttons.
                    .listRowInsets(EdgeInsets(top: 20, leading: 0, bottom: 20, trailing: 0))
            }
            .listRowBackground(Color.clear)
        }
        .daciteListStyle()
        .navigationTitle("Add Goal")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: store.clearSaveError)
    }
}

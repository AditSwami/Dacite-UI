//
//  TaskFormFields.swift
//  Dacite-UI
//
//  The title and description sections at the top of the Add Task and Edit Task forms.
//

import SwiftUI

struct TaskFormFields: View {
    @Bindable var form: TaskForm
    /// Puts the cursor in the title when the page opens.
    var autofocus = false
    @FocusState private var isTitleFocused: Bool

    var body: some View {
        Section {
            TextField("What needs to get done?", text: $form.title)
                .accessibilityLabel("Title")
                .focused($isTitleFocused)
                .onAppear { if autofocus { isTitleFocused = true } }
        } header: {
            SectionHeader(title: "Title")
        }
        .daciteRows()

        Section {
            TextField("Any details worth remembering?", text: $form.description, axis: .vertical)
                .lineLimit(4...8)
                .accessibilityLabel("Description")
        } header: {
            SectionHeader(title: "Description")
        }
        .daciteRows()
    }
}

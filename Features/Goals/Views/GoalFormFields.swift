//
//  GoalFormFields.swift
//  Dacite-UI
//
//  The title and description sections at the top of the Add Goal and Edit Goal forms.
//

import SwiftUI

struct GoalFormFields: View {
    @Bindable var form: GoalForm
    /// Puts the cursor in the title when the page opens.
    var autofocus = false
    @FocusState private var isTitleFocused: Bool

    var body: some View {
        Section {
            TextField("What do you want to achieve?", text: $form.title)
                .accessibilityLabel("Title")
                .focused($isTitleFocused)
                .onAppear { if autofocus { isTitleFocused = true } }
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
    }
}

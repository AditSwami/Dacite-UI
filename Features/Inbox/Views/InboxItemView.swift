//
//  InboxItemView.swift
//  Dacite-UI
//
//  One suggestion, opened from the inbox and laid out like AddTaskView: its title, description, due date and goal,
//  then what else is due the same day. Save keeps the changes; Accept and Dismiss close the page once the
//  suggestion has left the inbox. Opening it marks it as read; going back changes nothing else.
//

import SwiftUI

struct InboxItemView: View {
    @Environment(InboxStore.self) private var inbox
    @Environment(GoalStore.self) private var goals
    @Environment(\.dismiss) private var dismiss
    /// As it was when the page was opened.
    private let item: InboxItem
    @State private var form: TaskForm

    init(item: InboxItem) {
        self.item = item
        _form = State(initialValue: TaskForm(suggestion: item))
    }

    var body: some View {
        Form {
            TaskFormFields(form: form)

            Section {
                DatePicker("Due date", selection: $form.deadline, displayedComponents: .date)
                // Not a picker: the backend can't move a suggestion to another goal.
                if let goalName = goals.shortName(for: item.gid) {
                    LabeledContent("Goal", value: goalName)
                }
            } footer: {
                if let hint = form.validationHint {
                    MessageLabel(text: hint, kind: .hint)
                }
            }
            .daciteRows()

            Section {
                SameDayTasks(day: form.deadline, suggestions: inbox.suggestions(dueOn: form.deadline, besides: item))
            } header: {
                SectionHeader(title: "Same day")
            }
            .daciteRows()

            Section {
                InboxItemActions(item: item, form: form) { dismiss() }
                    // The vertical inset keeps the row's rounded corners from clipping the buttons.
                    .listRowInsets(EdgeInsets(top: 20, leading: 0, bottom: 20, trailing: 0))
            }
            .listRowBackground(Color.clear)
        }
        .daciteListStyle()
        .safeAreaInset(edge: .top) {
            if let error = inbox.actionError {
                MessageLabel(text: error)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Theme.background)
            }
        }
        .navigationTitle("Suggestion")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            inbox.clearActionError()
            Task { await inbox.markRead(item) }   // not .task: leaving right away would cancel it
        }
        .onDisappear(perform: inbox.clearActionError)
    }
}

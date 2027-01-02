//
//  QuickAddBar.swift
//  Dacite-UI
//
//  A bar that adds a task or subtask in one line. While it's in use it also
//  offers the due date and, without a goal given, which goal the task is for.
//

import SwiftUI

struct QuickAddBar: View {
    @Environment(TaskStore.self) private var store
    @Environment(GoalStore.self) private var goals
    /// Tasks go to this goal. Without it, the bar shows a goal picker.
    var goal: Goal? = nil
    var parent: GoalTask? = nil
    @State private var form: TaskForm
    @State private var addedCount = 0
    @State private var isFocused = false

    init(goal: Goal? = nil, parent: GoalTask? = nil) {
        self.goal = goal
        self.parent = parent
        let form = TaskForm()
        if let parent, !DueDateText.isOverdue(parent.deadline) { form.deadline = parent.deadline }
        _form = State(initialValue: form)
    }

    private var isExpanded: Bool { isFocused || !form.title.isEmpty }
    /// Worked out when needed, because goals load after the bar appears.
    private var goalID: Goal.ID? {
        if let parent { return parent.gid }
        if let goal { return goals.taskDestination(goal.id) }
        return goals.taskDestination(form.goalID) ?? goals.defaultGoal?.id
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                Image(systemName: "plus")
                    .foregroundStyle(Theme.accentText)
                    .accessibilityHidden(true)
                EntryField(placeholder: parent == nil ? "Add a task" : "Add a subtask", text: $form.title, isFocused: $isFocused, onReturn: submit)
            }
            .frame(minHeight: 44)

            if isExpanded {
                HStack(spacing: 8) {
                    if goal == nil && parent == nil {
                        Menu {
                            Picker("Goal", selection: Binding(get: { goalID }, set: { form.goalID = $0 })) {
                                ForEach(goals.taskDestinations) { Text($0.title).tag(Goal.ID?.some($0.id)) }
                            }
                        } label: {
                            InfoTile(systemImage: "target", text: goalID.flatMap(goals.shortName(for:)) ?? "", tint: Theme.accentText)
                        }
                        .accessibilityLabel("Goal")
                        .accessibilityValue(goalID.flatMap(goals.shortName(for:)) ?? "")
                    }
                    Spacer(minLength: 0)
                    DatePicker("Due date", selection: $form.deadline, displayedComponents: .date)
                        .datePickerStyle(.compact)
                        .labelsHidden()
                        .fixedSize()
                }
                .tint(Theme.accentText)
                .frame(minHeight: 44)

                if let error = store.saveError {
                    MessageLabel(text: error)
                        .font(.subheadline)
                        .padding(.bottom, 10)
                }
            }
        }
        .padding(.horizontal, 18)
        // Tinted, or the list shows through the text. A capsule while it's one line.
        .glassEffect(.regular.tint(Theme.surface.opacity(0.85)), in: .rect(cornerRadius: 22))
        // Glass lets taps through, and they would open the row behind it.
        .contentShape(.rect(cornerRadius: 22))
        .onTapGesture { isFocused = true }
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
        .animation(.snappy, value: isExpanded)
        .sensoryFeedback(.success, trigger: addedCount)
        .onAppear(perform: store.clearSaveError)
        .onChange(of: isFocused) {
            // The bar lives as long as the app, so its day can be yesterday's.
            if parent == nil && isFocused && DueDateText.isOverdue(form.deadline) { form.deadline = .now }
        }
    }

    /// Return adds the task and keeps the keyboard up for the next one. With nothing typed it closes the keyboard.
    private func submit() {
        guard form.hasTitle else {
            isFocused = false
            return
        }
        form.goalID = goalID
        let sent = form
        form = TaskForm(after: sent)
        Task {
            if await store.create(sent, parentID: parent?.id) {
                addedCount += 1
            } else if !form.hasTitle {
                form = sent   // so no text is lost
            }
        }
    }
}

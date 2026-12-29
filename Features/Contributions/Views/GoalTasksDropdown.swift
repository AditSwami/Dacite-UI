//
//  GoalTasksDropdown.swift
//  Dacite-UI
//
//  The tasks finished for one goal, folded behind a row that says how many there are.
//

import SwiftUI

struct GoalTasksDropdown: View {
    let tasks: [CompletedTask]
    /// Closed until the user asks for the tasks.
    @State private var isOpen = false

    /// A button and plain rows rather than `DisclosureGroup`, whose chevron in a list can't be tinted.
    var body: some View {
        Button {
            withAnimation { isOpen.toggle() }
        } label: {
            HStack {
                Text(label)
                    .monospacedDigit()
                Spacer()
                Image(systemName: "chevron.right")
                    .rotationEffect(.degrees(isOpen ? 90 : 0))
                    .accessibilityHidden(true)
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Theme.accentText)
            .contentShape(.rect)   // the whole row toggles, not just the words
        }
        .buttonStyle(.plain)
        .accessibilityValue(isOpen ? "Expanded" : "Collapsed")

        if isOpen {
            ForEach(tasks) { task in
                CompletedTaskRow(task: task)
            }
        }
    }

    private var label: String {
        if isOpen { return "Hide tasks" }
        return tasks.count == 1 ? "View 1 task" : "View \(tasks.count) tasks"
    }
}

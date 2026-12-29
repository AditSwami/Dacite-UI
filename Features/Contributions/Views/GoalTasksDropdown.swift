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

    var body: some View {
        DisclosureGroup(isExpanded: $isOpen) {
            ForEach(tasks) { task in
                CompletedTaskRow(task: task)
            }
        } label: {
            Text(label)
                .font(.subheadline.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(Theme.accentText)
        }
        .tint(Theme.accentText)   // the native chevron
    }

    private var label: String {
        if isOpen { return "Hide tasks" }
        return tasks.count == 1 ? "View 1 task" : "View \(tasks.count) tasks"
    }
}

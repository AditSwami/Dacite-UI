//
//  TaskForm.swift
//  Dacite-UI
//
//  What's typed on the Add Task, Edit Task and inbox suggestion screens and the quick add bar, and the rules for it.
//  TaskStore sends it, or InboxStore for a suggestion.
//

import Foundation
import Observation

@Observable @MainActor
final class TaskForm {
    var title = ""
    var description = ""
    var deadline = Date.now
    /// The goal the task is for; nil until one is picked.
    var goalID: Goal.ID?

    init(goalID: Goal.ID? = nil) {
        self.goalID = goalID
    }

    /// Empty, for the same goal and day as `form`, to type the next task.
    init(after form: TaskForm) {
        goalID = form.goalID
        deadline = form.deadline
    }

    /// Starts with what the task already has, for editing it.
    init(task: GoalTask) {
        title = task.title
        description = task.description ?? ""
        deadline = task.deadline
        goalID = task.gid
    }

    /// Starts with what an inbox suggestion proposes, for reviewing it.
    init(suggestion: InboxItem) {
        title = suggestion.title
        description = suggestion.description
        deadline = suggestion.deadline
        goalID = suggestion.gid
    }

    /// Something other than spaces is typed as the title.
    var hasTitle: Bool { !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    /// Shown under the fields before anything is sent. Nil when there's nothing to say.
    var validationHint: String? {
        // TODO(Adit): say what's wrong with what's typed so far. The backend (Tasks/Models.py) wants a
        // title of 1 to 50 characters and a goal. Decide if past due dates are allowed.
        nil
    }

    var isValid: Bool {
        // TODO(Adit): true when the title, goal and deadline follow the rules above.
        // Placeholder: always valid.
        true
    }
}

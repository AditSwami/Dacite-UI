//
//  GoalForm.swift
//  Dacite-UI
//
//  What's typed on the Add Goal and Edit Goal screens and the rules for it. GoalStore sends it.
//

import Foundation
import Observation

@Observable @MainActor
final class GoalForm {
    var title = ""
    var description = ""
    var deadline = Date.now

    init() {}

    /// Filled in with what the goal has now, for editing it.
    init(goal: Goal) {
        title = goal.title
        description = goal.description
        deadline = goal.deadline
    }

    /// Shown under the fields before anything is sent. Nil when there's nothing to say.
    var validationHint: String? {
        // TODO(Adit): say what's wrong with what's typed so far. The backend (Dacite/Goals/Models.py)
        // wants a title of 5+ characters and a description of 10+. Decide if past due dates are allowed.
        nil
    }

    var isValid: Bool {
        // TODO(Adit): true when the title, description and deadline follow the rules above.
        // Placeholder: always valid, so the buttons only follow how many goals are active.
        true
    }
}

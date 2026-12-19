//
//  TaskStore.swift
//  Dacite-UI
//
//  Today's focus tasks and which of them are done. Local only until the tasks endpoints are wired.
//

import Foundation
import Observation

@Observable @MainActor
final class TaskStore {
    private(set) var focus: [FocusTask]
    private(set) var completed: Set<FocusTask.ID> = []

    init(focus: [FocusTask]) {
        self.focus = focus
    }

    func isDone(_ task: FocusTask) -> Bool { completed.contains(task.id) }

    func isOverdue(_ task: FocusTask) -> Bool { !isDone(task) && DueDateText.isOverdue(task.due) }

    var focusRemaining: Int { focus.count - completed.count }

    func toggle(_ task: FocusTask) {
        if completed.contains(task.id) { completed.remove(task.id) } else { completed.insert(task.id) }
    }
}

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
    private(set) var focus: [GoalTask] = []
    private(set) var completed: Set<GoalTask.ID> = []
    private(set) var errorMessage: String?
    private let repo: TaskRepository

    init(repo: TaskRepository) {
        self.repo = repo
    }
    
    
    
    func loadTodaysTasks() async {
        do {
            focus = try await repo.getTodaysTasks()
            errorMessage = nil
        } catch {
            errorMessage = ErrorMessages.generic
        }
    }

    func isDone(_ task: GoalTask) -> Bool { completed.contains(task.id) }

    func isOverdue(_ task: GoalTask) -> Bool { !isDone(task) && DueDateText.isOverdue(task.deadline) }

    var focusRemaining: Int { focus.count - completed.count }

    func toggle(_ task: GoalTask) {
        if completed.contains(task.id) { completed.remove(task.id) } else { completed.insert(task.id) }
    }
}

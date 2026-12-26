//
//  TaskStore.swift
//  Dacite-UI
//
//  Today's focus tasks and which of them are done, plus each opened goal's tasks. Completing is local only for now.
//

import Foundation
import Observation

@Observable @MainActor
final class TaskStore {
    private(set) var tasks: [GoalTask] = []
    private(set) var completed: Set<GoalTask.ID> = []
    private(set) var errorMessage: String?
    /// Every task of each goal that has been opened. A goal that isn't here hasn't loaded.
    private(set) var goalTasks: [Goal.ID: [GoalTask]] = [:]
    /// Ready to show when the last fetch of a goal's tasks failed.
    private(set) var goalTasksError: String?
    private(set) var isSaving = false
    /// Ready-to-show text for the Add Task screen.
    private(set) var saveError: String?
    private let repo: TaskRepository

    init(repo: TaskRepository) {
        self.repo = repo
    }
    
    
    
    func loadTodaysTasks() async {
        do {
            tasks = try await repo.getTodaysTasks()
            errorMessage = nil
        } catch {
            errorMessage = ErrorMessages.generic
        }
    }

    /// A goal's tasks in the order the goal page shows them; nil until they have loaded.
    func tasks(for goal: Goal) -> [GoalTask]? {
        // TODO(Adit): order them for the timeline (soonest deadline first?). Placeholder: the server's order.
        goalTasks[goal.id]
    }

    /// Fetches every task of one goal.
    func loadTasks(for goal: Goal) async {
        do {
            goalTasks[goal.id] = try await repo.getGoalsTasks(gid: goal.id)
            goalTasksError = nil
        } catch {
            // TODO(Adit): set `goalTasksError` with ErrorMessages.text(for:in:), sign out on a 401, and ignore
            // the cancellation thrown when the user leaves the page before it has loaded.
            // Until then the page keeps showing a spinner when the tasks can't be fetched.
        }
    }

    /// Fetches every task of several goals, one goal after another.
    func loadTasks(for goals: [Goal]) async {
        for goal in goals { await loadTasks(for: goal) }
    }

    // MARK: - Adding

    /// The tasks of every goal due the same day as `day`; nil while that can't be worked out.
    func tasks(dueOn day: Date) -> [GoalTask]? {
        // TODO(Adit): from `goalTasks`, keep the ones due on `day` (Calendar's isDate(_:inSameDayAs:)) and
        // pick their order. Decide if done tasks count. Return nil until every goal has loaded, so the
        // page doesn't say a day is free when it isn't. Placeholder: always nil.
        nil
    }

    func canSave(_ form: TaskForm) -> Bool { form.isValid && !isSaving }

    /// True if the server saved the task.
    func create(_ form: TaskForm) async -> Bool {
        // TODO(Adit): send it with `repo.create(gid:title:description:deadline:)`, with `isSaving` on
        // meanwhile. Add the new task to `goalTasks` (and to `tasks` if it's due today), or set `saveError`
        // with ErrorMessages.text(for:in:) and sign out on a 401. Until then Save does nothing.
        false
    }

    func clearSaveError() { saveError = nil }

    // MARK: - Per task

    func isDone(_ task: GoalTask) -> Bool { completed.contains(task.id) }

    func isOverdue(_ task: GoalTask) -> Bool { !isDone(task) && DueDateText.isOverdue(task.deadline) }

    var focusRemaining: Int { tasks.count - completed.count }

    // TODO(Adit): send it with `repo.complete(id:)` and put it back if that fails. The server deletes a
    // completed task, so decide whether it can still be undone. Until then it's forgotten on relaunch.
    func toggle(_ task: GoalTask) {
        if completed.contains(task.id) { completed.remove(task.id) } else { completed.insert(task.id) }
    }
}

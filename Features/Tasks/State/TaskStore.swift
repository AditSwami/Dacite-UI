//
//  TaskStore.swift
//  Dacite-UI
//
//  Today's focus tasks and each opened goal's tasks, plus the ones just completed or deleted, which can be undone.
//

import Foundation
import Observation

@Observable @MainActor
final class TaskStore {
    /// Where the goal page's "Next 7 days" and "Next 30 days" groups end, in days from today.
    static let soonDays = 7
    static let laterDays = 30
    /// How long a completed or deleted task can be put back.
    static let undoTime: Duration = .seconds(5 * 60)

    private(set) var tasks: [GoalTask] = []
    /// Tasks just completed or deleted, newest last, until they can't be undone and the server has confirmed.
    private(set) var removed: [RemovedTask] = []
    private(set) var errorMessage: String?
    /// Ready to show when the last task couldn't be completed, deleted or undone.
    private(set) var removeError: String?
    /// Every task of each goal that has been opened. A goal that isn't here hasn't loaded.
    private(set) var goalTasks: [Goal.ID: [GoalTask]] = [:]
    /// Ready to show when the last fetch of a goal's tasks failed.
    private(set) var goalTasksError: String?
    private(set) var isSaving = false
    /// Ready-to-show text for the Add Task and Edit Task screens.
    private(set) var saveError: String?
    private let repo: TaskRepository

    init(repo: TaskRepository) {
        self.repo = repo
    }

    func loadTodaysTasks() async {
        do {
            tasks = try await repo.getTodaysTasks(from: .daysFromToday(0), to: .daysFromToday(1))
            errorMessage = nil
        } catch {
            errorMessage = ErrorMessages.generic
        }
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

    // MARK: - Adding and editing

    func canSave(_ form: TaskForm) -> Bool { form.isValid && !isSaving }

    /// True if the server saved the task.
    func create(_ form: TaskForm) async -> Bool {
        defer { isSaving = false }
        isSaving = true
        do {
            guard let goalID = form.goalID else { return false }
            let res = try await repo.create(gid: goalID, title: form.title, description: form.description, deadline: form.deadline)
            tasks.append(res)
            return true
        } catch {
            saveError = ErrorMessages.generic
            return false
        }
    }

    /// True if the server saved the changes.
    func update(_ task: GoalTask, with form: TaskForm) async -> Bool {
        // TODO(Adit): send the title, description and deadline with `repo.update(id:...)`, then pass the task it
        // answers with to `replace(_:)` so every list and the task's page show it. Set `isSaving` while it runs,
        // and `saveError` with ErrorMessages.text(for:in:) if it fails.
        // Placeholder: sends nothing, so Save leaves the screen open.
        false
    }

    func clearSaveError() { saveError = nil }

    // MARK: - Completing and deleting

    /// Ticks the task and tells the server right away. The task stays in the lists as done.
    /// Returns the day to add to the contributions, or nil if it failed.
    func complete(_ task: GoalTask) async -> ContributionDay? {
        guard let entry = startRemoving(task, by: .complete) else { return nil }
        let request = Task { try await repo.complete(id: task.id) }
        change(entry) { $0.completion = request }
        do {
            let log = try await request.value
            Task { await finishCompleting(entry) }
            return log
        } catch {
            putBack(entry, error: error)
            return nil
        }
    }

    /// Hides the task, then tells the server once it's too late to undo.
    func delete(_ task: GoalTask) async {
        guard let entry = startRemoving(task, by: .delete), await undoTimeRanOut(for: entry) else { return }
        change(entry) { $0.isSending = true }
        do {
            try await repo.delete(id: task.id)
            tasks.removeAll { $0.id == task.id }
            goalTasks[task.gid]?.removeAll { $0.id == task.id }
            putBack(entry)
        } catch {
            putBack(entry, error: error)
        }
    }

    /// Puts back a task that was just completed or deleted. The server is told if it was completed; if that
    /// fails, the task stays done. Returns the day to take back out of the contributions, if there is one.
    func undo(_ task: GoalTask) async -> ContributionDay? {
        guard let entry = removal(of: task), entry.canUndo else { return nil }
        removeError = nil
        guard entry.removal == .complete else {   // the server doesn't know about a deletion yet
            putBack(entry)
            return nil
        }
        change(entry) { $0.isUndoing = true }
        entry.wait?.cancel()
        // If completing failed there's nothing to undo, and `complete` puts the task back.
        guard let log = try? await entry.completion?.value else { return nil }
        do {
            let restored = try await repo.undoComplete(id: task.id)
            replace(restored)
            putBack(entry)
            return log
        } catch {
            change(entry) { $0.isUndoing = false }
            removeError = ErrorMessages.text(for: error, in: .general)
            Task { await finishCompleting(entry) }   // time to try again
            return nil
        }
    }

    /// Ends the time to undo for every task, and returns once the server has answered.
    func finishRemovals() async {
        while !removed.isEmpty {
            removed.forEach { $0.wait?.cancel() }
            try? await Task.sleep(for: .milliseconds(50))
        }
    }

    /// Nil if the task is already being completed or deleted.
    private func startRemoving(_ task: GoalTask, by removal: TaskRemoval) -> RemovedTask? {
        guard self.removal(of: task) == nil else { return nil }
        let entry = RemovedTask(task: task, removal: removal)
        removed.append(entry)
        removeError = nil
        return entry
    }

    /// Once it's too late to undo, keeps the task in the lists as done.
    private func finishCompleting(_ entry: RemovedTask) async {
        guard await undoTimeRanOut(for: entry) else { return }
        var done = entry.task
        done.status = true
        replace(done)
        putBack(entry)
    }

    /// Waits out `undoTime`, or less if `finishRemovals` cuts it short. False if the task was undone.
    private func undoTimeRanOut(for entry: RemovedTask) async -> Bool {
        guard removed.contains(where: { $0.id == entry.id && $0.canUndo }) else { return false }
        let wait = Task { try await Task.sleep(for: Self.undoTime) }
        change(entry) { $0.wait = wait }
        _ = await wait.result
        return removed.contains { $0.id == entry.id && $0.canUndo }
    }

    private func change(_ entry: RemovedTask, _ update: (inout RemovedTask) -> Void) {
        guard let index = removed.firstIndex(where: { $0.id == entry.id }) else { return }
        update(&removed[index])
    }

    private func replace(_ task: GoalTask) {
        tasks = tasks.map { $0.id == task.id ? task : $0 }
        goalTasks[task.gid] = goalTasks[task.gid]?.map { $0.id == task.id ? task : $0 }
    }

    /// Forgets the removal, so the task shows as it was if it's still in a list.
    private func putBack(_ entry: RemovedTask, error: Error? = nil) {
        change(entry) { $0.wait?.cancel() }   // `entry` may be a copy from before the wait began
        removed.removeAll { $0.id == entry.id }
        if let error { removeError = ErrorMessages.text(for: error, in: .general) }
    }
}

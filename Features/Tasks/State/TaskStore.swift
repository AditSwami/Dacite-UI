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
            tasks = try await repo.getTodaysTasks(to: .daysFromToday(1))
            errorMessage = nil
        } catch let error as APIError where error.isCancelled {
            // The user left the screen before the answer came: keep what's there.
        } catch {
            errorMessage = ErrorMessages.text(for: error, in: .general)
        }
    }

    /// Fetches every task of one goal.
    func loadTasks(for goal: Goal) async {
        await loadTasks(for: goal.id)
    }

    func loadTasks(for goalID: Goal.ID) async {
        do {
            goalTasks[goalID] = try await repo.getGoalsTasks(gid: goalID)
            goalTasksError = nil
        } catch {
            // TODO(Adit): set `goalTasksError` with ErrorMessages.text(for:in:), sign out on a 401, and ignore
            // the cancellation thrown when the user leaves the page before it has loaded.
            // Until then the page keeps showing a spinner when the tasks can't be fetched.
        }
    }

    /// Fetches every task of several goals, side by side.
    func loadTasks(for goals: [Goal]) async {
        await withTaskGroup(of: Void.self) { group in
            for goal in goals { group.addTask { await self.loadTasks(for: goal) } }
        }
    }

    // MARK: - Sign out

    /// Forgets everything, so the next user starts empty.
    func reset() {
        // Ends each pending undo wait first, or it would sleep on for a task that's no longer held.
        removed.forEach { $0.wait?.cancel() }
        removed = []
        tasks = []
        goalTasks = [:]
        errorMessage = nil
        removeError = nil
        goalTasksError = nil
        isSaving = false
        saveError = nil
    }

    // MARK: - Deleted goals

    /// Drops a deleted goal's tasks, including any still waiting to be undone.
    func forgetTasks(of goalID: Goal.ID) {
        removed.filter { $0.task.gid == goalID }.forEach { $0.wait?.cancel() }
        removed.removeAll { $0.task.gid == goalID }
        tasks.removeAll { $0.gid == goalID }
        goalTasks[goalID] = nil
    }

    // MARK: - Adding and editing

    func canSave(_ form: TaskForm) -> Bool { form.isValid && form.goalID != nil && !isSaving }

    /// True if the server saved the task.
    func create(_ form: TaskForm, parentID: Int? = nil) async -> Bool {
        guard canSave(form), let goalID = form.goalID else { return false }
        isSaving = true
        defer { isSaving = false }
        saveError = nil
        do {
            let task = try await repo.create(gid: goalID, title: form.title,
                                             description: form.description.isEmpty ? nil : form.description,
                                             deadline: form.deadline.endOfDay(), parentID: parentID)
            add(task)   // Today's list and the goal's page
            return true
        } catch {
            saveError = ErrorMessages.text(for: error, in: .general)
            return false
        }
    }

    /// Shows a task the server has already made, like an accepted suggestion.
    func add(_ task: GoalTask) {
        tasks.append(task)
        goalTasks[task.gid]?.append(task)   // a goal that hasn't loaded gets it when it does
    }

    /// True if the server saved the changes.
    func update(_ task: GoalTask, with form: TaskForm) async -> Bool {
        guard canSave(form) else { return false }
        isSaving = true
        defer { isSaving = false }
        saveError = nil
        do {
            // An empty description is sent as is: the backend reads nil as "leave unchanged", so "" clears it.
            let saved = try await repo.update(id: task.id, title: form.title, description: form.description,
                                              deadline: form.deadline.endOfDay())
            replace(saved)
            // Today's list only holds tasks that were due today, so one moved to today isn't in it yet.
            if !tasks.contains(where: { $0.id == saved.id }) { tasks.append(saved) }
            return true
        } catch {
            saveError = ErrorMessages.text(for: error, in: .general)
            return false
        }
    }

    func clearSaveError() { saveError = nil }

    // MARK: - Completing and deleting

    /// Ticks the task and tells the server right away. The task stays in the lists as done.
    /// Returns the day to add to the contributions, or nil if it failed.
    func complete(_ task: GoalTask) async -> ContributionDay? {
        await remove(task, by: .complete) { [repo] in try await repo.complete(id: task.id) }
    }

    /// Marks the task as deleted and tells the server right away. The task stays in the lists until it can't be undone.
    func delete(_ task: GoalTask) async {
        _ = await remove(task, by: .delete) { [repo] in
            try await repo.delete(id: task.id)
            return nil   // a deletion isn't logged
        }
    }

    /// Puts back a task that was just completed or deleted, and tells the server. If that fails, the task
    /// stays done or deleted. Returns the day to take back out of the contributions, if there is one.
    func undo(_ task: GoalTask) async -> ContributionDay? {
        guard let entry = removal(of: task), entry.canUndo else { return nil }
        removeError = nil
        change(entry) { $0.isUndoing = true }
        entry.wait?.cancel()
        // If the server never removed it there's nothing to undo, and `remove` puts the task back.
        guard let request = entry.request, case .success(let log) = await request.result else { return nil }
        do {
            let restored = try await repo.undoComplete(id: task.id)
            replace(restored)
            putBack(entry)
            if entry.removal == .delete && hasDeletedSubtasks(of: task) {
                await loadTasks(for: task.gid)
                await loadTodaysTasks()
            }
            return log
        } catch {
            change(entry) { $0.isUndoing = false }
            removeError = ErrorMessages.text(for: error, in: .general)
            Task { await finishRemoving(entry) }   // time to try again
            return nil
        }
    }

    /// Ends Undo for the given goal, or for every task on backgrounding, and waits for the server.
    func finishRemovals(for goalID: Goal.ID? = nil) async {
        while true {
            let matching = removed.indices.filter { goalID == nil || removed[$0].task.gid == goalID }
            guard !matching.isEmpty else { return }
            for index in matching {
                if goalID != nil && !removed[index].endedForGoalFinish {
                    removed[index].endedForGoalFinish = true
                }
                removed[index].wait?.cancel()
            }
            try? await Task.sleep(for: .milliseconds(50))
        }
    }

    /// Marks the task as completed or deleted, then sends that to the server. If it fails, the task is put back.
    /// Returns what the server logged. Does nothing if the task was already completed or deleted.
    private func remove(_ task: GoalTask, by removal: TaskRemoval,
                        send: @escaping () async throws -> ContributionDay?) async -> ContributionDay? {
        guard canRemove(task) else { return nil }
        let request = Task { try await send() }
        let entry = RemovedTask(task: task, removal: removal, request: request)
        removed.append(entry)
        removeError = nil
        do {
            let log = try await request.value
            Task { await finishRemoving(entry) }
            return log
        } catch {
            putBack(entry, error: error)
            return nil
        }
    }

    /// Once it's too late to undo, marks the task in the lists as done or deleted, as the server has it.
    private func finishRemoving(_ entry: RemovedTask) async {
        guard await undoTimeRanOut(for: entry) else { return }
        var task = entry.task
        task.status = entry.removal == .complete
        task.removedAt = entry.removedAt
        replace(task)
        putBack(entry)
    }

    /// Waits out `undoTime`, or less if `finishRemovals` cuts it short. False if the task was undone.
    private func undoTimeRanOut(for entry: RemovedTask) async -> Bool {
        guard let current = removed.first(where: { $0.id == entry.id }), !current.isUndoing else { return false }
        if current.endedForGoalFinish { return true }
        let wait = Task { try await Task.sleep(for: Self.undoTime) }
        change(entry) { $0.wait = wait }
        _ = await wait.result
        return removed.contains { $0.id == entry.id && !$0.isUndoing }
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

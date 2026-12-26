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
    /// How long a completed or deleted task can be put back before the server is told.
    static let undoTime: Duration = .seconds(5)

    private(set) var tasks: [GoalTask] = []
    /// Tasks just completed or deleted, newest last, until the server confirms.
    private(set) var removed: [RemovedTask] = []
    @ObservationIgnored private var waits: [RemovedTask.ID: Task<Void, Error>] = [:]
    private(set) var errorMessage: String?
    /// Ready to show when the last task couldn't be completed or deleted.
    private(set) var removeError: String?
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

    /// Today's tasks as shown: without the ones just deleted.
    var focusTasks: [GoalTask] { tasks.filter { !isRemoved($0, by: .delete) } }

    func loadTodaysTasks() async {
        do {
            tasks = try await repo.getTodaysTasks()
            errorMessage = nil
        } catch {
            errorMessage = ErrorMessages.generic
        }
    }

    /// A goal's tasks grouped by when they're due, soonest first; nil until they have loaded. Empty groups are left out.
    func taskGroups(for goal: Goal) -> [GoalTaskGroup]? {
        guard let tasks = goalTasks[goal.id] else { return nil }
        let sorted = tasks.filter { !isRemoved($0, by: .delete) }.sorted { $0.deadline < $1.deadline }
        // Sorted by deadline, so the groups come out in order too.
        return sorted.reduce(into: []) { groups, task in
            let title = groupTitle(for: task.deadline)
            if groups.last?.title == title {
                groups[groups.count - 1].tasks.append(task)
            } else {
                groups.append(GoalTaskGroup(title: title, tasks: [task]))
            }
        }
    }

    /// The heading a due date falls under, counted in calendar days from today.
    private func groupTitle(for deadline: Date) -> String {
        let calendar = Calendar.current
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: .now),
                                           to: calendar.startOfDay(for: deadline)).day ?? 0
        return switch days {
        case ..<0: "Overdue"
        case 0: "Today"
        case 1: "Tomorrow"
        case ...Self.soonDays: "Next \(Self.soonDays) days"
        case ...Self.laterDays: "Next \(Self.laterDays) days"
        default: "\(Self.laterDays)+ days"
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

    func clearSaveError() { saveError = nil }

    // MARK: - Per task

    func isDone(_ task: GoalTask) -> Bool { isRemoved(task, by: .complete) }

    func isOverdue(_ task: GoalTask) -> Bool { !isDone(task) && DueDateText.isOverdue(task.deadline) }

    private func isRemoved(_ task: GoalTask, by removal: TaskRemoval) -> Bool {
        removed.contains { $0.task.id == task.id && $0.removal == removal }
    }

    // MARK: - Completing and deleting

    /// The newest removal that can still be undone.
    var undoable: RemovedTask? { removed.last { !$0.isSending } }

    /// Ticks the task, then tells the server once it's too late to undo.
    /// Returns the day to add to the contributions, or nil if it was undone or failed.
    func complete(_ task: GoalTask) async -> ContributionDay? {
        await remove(task, by: .complete) { try await self.repo.complete(id: task.id) }
    }

    /// Hides the task, then tells the server once it's too late to undo.
    func delete(_ task: GoalTask) async {
        _ = await remove(task, by: .delete) { try await self.repo.delete(id: task.id) }
    }

    /// Puts back a task that was just completed or deleted. Does nothing once the server is being told.
    func undo(_ task: GoalTask) {
        guard let index = removed.firstIndex(where: { $0.task.id == task.id && !$0.isSending }) else { return }
        waits[removed.remove(at: index).id]?.cancel()
    }

    /// Tells the server about every removal now, and returns once it has answered.
    func finishRemovals() async {
        waits.values.forEach { $0.cancel() }
        while !removed.isEmpty { try? await Task.sleep(for: .milliseconds(50)) }
    }

    /// Keeps the task in `removed` while it can be undone, then sends it and drops it from every list.
    /// If sending fails, the task goes back to how it was and `removeError` says why.
    private func remove<T>(_ task: GoalTask, by removal: TaskRemoval, send: () async throws -> T) async -> T? {
        guard !removed.contains(where: { $0.task.id == task.id }) else { return nil }
        let entry = RemovedTask(task: task, removal: removal)
        removed.append(entry)
        removeError = nil

        // Cancelled early by `undo` (which also takes it out of `removed`) or `finishRemovals`.
        let wait = Task { try await Task.sleep(for: Self.undoTime) }
        waits[entry.id] = wait
        _ = await wait.result
        waits[entry.id] = nil

        guard let index = removed.firstIndex(where: { $0.id == entry.id }) else { return nil }   // undone
        removed[index].isSending = true
        defer { removed.removeAll { $0.id == entry.id } }
        do {
            let answer = try await send()
            tasks.removeAll { $0.id == task.id }
            goalTasks[task.gid]?.removeAll { $0.id == task.id }
            return answer
        } catch {
            removeError = ErrorMessages.text(for: error, in: .general)
            return nil
        }
    }
}

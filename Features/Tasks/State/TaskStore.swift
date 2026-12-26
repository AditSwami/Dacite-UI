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
    /// Where the goal timeline's "Next 7 days" and "Next 30 days" groups end, in days from today.
    static let soonDays = 7
    static let laterDays = 30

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

    /// A goal's tasks grouped by when they're due, soonest first; nil until they have loaded. Empty groups are left out.
    func taskGroups(for goal: Goal) -> [GoalTaskGroup]? {
        guard let tasks = goalTasks[goal.id] else { return nil }
        let sorted = tasks.sorted { $0.deadline < $1.deadline }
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

    /// The timeline heading a due date falls under, counted in calendar days from today.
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

    func isDone(_ task: GoalTask) -> Bool { completed.contains(task.id) }

    func isOverdue(_ task: GoalTask) -> Bool { !isDone(task) && DueDateText.isOverdue(task.deadline) }

    var focusRemaining: Int { tasks.count - completed.count }

    // TODO(Adit): send it with `repo.complete(id:)` and put it back if that fails. The server deletes a
    // completed task, so decide whether it can still be undone. Until then it's forgotten on relaunch.
    func toggle(_ task: GoalTask) {
        if completed.contains(task.id) { completed.remove(task.id) } else { completed.insert(task.id) }
    }
}

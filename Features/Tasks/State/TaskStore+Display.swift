//
//  TaskStore+Display.swift
//  Dacite-UI
//
//  What the screens show, worked out from what TaskStore holds: which tasks are visible, done, deleted
//  or overdue, and a goal's tasks in groups (Overdue, Today, Tomorrow…).
//

import Foundation

extension TaskStore {
    /// Today's tasks as shown:  the ones due today and ones overdue, by the phone's calendar.
    var focusTasks: [GoalTask] {
        tasks.filter { isShown($0) && $0.deadline < .daysFromToday(1) }
    }

    /// The newest removal that can still be undone.
    var undoable: RemovedTask? { removed.last(where: \.canUndo) }

    /// A goal's tasks grouped by when they're due, soonest first; nil until they have loaded. Empty groups are left out.
    func taskGroups(for goal: Goal) -> [GoalTaskGroup]? {
        guard let tasks = goalTasks[goal.id] else { return nil }
        let sorted = tasks.filter { $0.parentId == nil && isShown($0) }.sorted { $0.deadline < $1.deadline }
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

    /// The tasks of `goals` due the same day as `day`, without deleted ones; nil until every goal's tasks have loaded,
    /// so a day is never called free too early.
    func tasks(dueOn day: Date, for goals: [Goal]) -> [GoalTask]? {
        guard goals.allSatisfy({ goalTasks[$0.id] != nil }) else { return nil }
        return goals.flatMap { goalTasks[$0.id] ?? [] }
            .filter { !isDeleted($0) && !hasDeletedParent($0) && Calendar.current.isDate($0.deadline, inSameDayAs: day) }
            .sorted { $0.deadline < $1.deadline }
    }

    /// Unfinished tasks of the active goals among `goals`; nil until each of those has its tasks loaded.
    func ongoingCount(for goals: [Goal]) -> Int? {
        let active = goals.filter { $0.status == .active }
        guard active.allSatisfy({ goalTasks[$0.id] != nil }) else { return nil }
        return active.flatMap { goalTasks[$0.id] ?? [] }.count { canRemove($0) && !hasDeletedParent($0) }
    }

    /// A goal's tasks neither done nor deleted; nil until they have loaded.
    /// Not `canRemove`: a task being undone is already open again.
    func openCount(for goal: Goal) -> Int? {
        goalTasks[goal.id]?.count { !isDone($0) && !isDeleted($0) && !hasDeletedParent($0) }
    }

    func subtasks(of task: GoalTask) -> [GoalTask] {
        (goalTasks[task.gid] ?? tasks).filter { $0.parentId == task.id && isShown($0) }
            .sorted { $0.deadline < $1.deadline }
    }

    func openSubtaskCount(for task: GoalTask) -> Int {
        guard !isDeleted(task) else { return 0 }
        return (goalTasks[task.gid] ?? tasks).count {
            $0.parentId == task.id && !isDone($0) && !isDeleted($0)
        }
    }

    /// A fetch during a parent's undo window may already include the server's cascading deletion.
    func hasDeletedSubtasks(of task: GoalTask) -> Bool {
        (goalTasks[task.gid] ?? []).contains { $0.parentId == task.id && isDeleted($0) }
            || tasks.contains { $0.parentId == task.id && isDeleted($0) }
    }

    private func hasDeletedParent(_ task: GoalTask) -> Bool {
        guard let parentID = task.parentId else { return false }
        let parent = goalTasks[task.gid]?.first { $0.id == parentID }
            ?? tasks.first { $0.id == parentID }
            ?? removed.first { $0.task.id == parentID }?.task
        return parent.map(isDeleted) ?? false
    }

    // MARK: - Per task

    /// The task as the lists hold it now, for a page opened with an older copy. That copy, if no list has it.
    func latest(_ task: GoalTask) -> GoalTask {
        goalTasks[task.gid]?.first { $0.id == task.id } ?? tasks.first { $0.id == task.id } ?? task
    }

    /// Just completed here, or sent by the server as done (`status` is true).
    func isDone(_ task: GoalTask) -> Bool { removal(of: task).map { $0.removal == .complete && !$0.isUndoing } ?? task.status }

    /// Just deleted here, or sent by the server as deleted (removed, but not done).
    func isDeleted(_ task: GoalTask) -> Bool {
        removal(of: task).map { $0.removal == .delete && !$0.isUndoing } ?? (task.removedAt != nil && !task.status)
    }

    func isOverdue(_ task: GoalTask) -> Bool {
        !isDone(task) && !isDeleted(task) && DueDateText.isOverdue(task.deadline)
    }

    /// Neither completed nor deleted. The server refuses to do either to a task that already is.
    func canRemove(_ task: GoalTask) -> Bool { removal(of: task) == nil && task.removedAt == nil && !task.status }

    /// Hides a deleted task once it's too old to undo, when the server deletes it for good. Done ones stay,
    /// ticked, for as long as the server sends them.
    func isShown(_ task: GoalTask) -> Bool {
        guard !hasDeletedParent(task) else { return false }
        guard isDeleted(task), removal(of: task) == nil, let removedAt = task.removedAt else { return true }
        return Date.now < removedAt.addingTimeInterval(TimeInterval(Self.undoTime.components.seconds))
    }

    func removal(of task: GoalTask) -> RemovedTask? { removed.first { $0.task.id == task.id } }
}

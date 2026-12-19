//
//  TodayStore.swift
//  Dacite-UI
//
//  Goals and focus tasks for the Today screen, and the rules for ordering and completing them.
//

import Foundation
import Observation

@Observable @MainActor
final class TodayStore {
    /// How far back "this week" looks when ranking goals by attention.
    static let attentionWindowDays = 7
    /// A goal with no task done for this many days gets a warning.
    static let staleAfterDays = 5

    private(set) var focus: [FocusTask]
    private(set) var completed: Set<FocusTask.ID> = []
    private let allGoals: [GoalSummary]
    private let calendar = Calendar.current

    init(goals: [GoalSummary], focus: [FocusTask]) {
        self.allGoals = goals
        self.focus = focus
    }

    // MARK: - Goals

    /// Least-worked goal first: fewest tasks done this week, then longest since last worked on.
    var goals: [GoalSummary] {
        allGoals.sorted {
            (tasksThisWeek($0), lastWorkedOn($0) ?? .distantPast) < (tasksThisWeek($1), lastWorkedOn($1) ?? .distantPast)
        }
    }

    func tasksThisWeek(_ goal: GoalSummary) -> Int {
        let start = calendar.date(byAdding: .day, value: -(Self.attentionWindowDays - 1), to: calendar.startOfDay(for: .now)) ?? .now
        return goal.activity.filter { $0.key >= start }.values.reduce(0, +)
    }

    func lastWorkedOn(_ goal: GoalSummary) -> Date? {
        goal.activity.filter { $0.value > 0 }.keys.max()
    }

    /// Whole days since the goal last had a task done. Nil if never.
    func idleDays(_ goal: GoalSummary) -> Int? {
        guard let last = lastWorkedOn(goal) else { return nil }
        return calendar.dateComponents([.day], from: last, to: calendar.startOfDay(for: .now)).day
    }

    /// Days untouched, only when worth a warning: the goal is behind pace and idle for
    /// `staleAfterDays` or more. Nil otherwise (an on-pace goal never warns).
    func staleDays(_ goal: GoalSummary) -> Int? {
        guard !goal.isOnPace, let idle = idleDays(goal), idle >= Self.staleAfterDays else { return nil }
        return idle
    }

    // MARK: - Focus

    func isDone(_ task: FocusTask) -> Bool { completed.contains(task.id) }

    func isOverdue(_ task: FocusTask) -> Bool { !isDone(task) && DueDateText.isOverdue(task.due) }

    var focusRemaining: Int { focus.count - completed.count }

    func toggle(_ task: FocusTask) {
        if completed.contains(task.id) { completed.remove(task.id) } else { completed.insert(task.id) }
    }
}

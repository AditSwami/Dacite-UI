//
//  ContributionStore.swift
//  Dacite-UI
//
//  Builds the heat map: one column per week (Sunday on top, like GitHub), for all goals or one goal.
//

import Foundation
import Observation

@Observable @MainActor
final class ContributionStore {
    /// How many weeks the heat map shows. More weeks means smaller boxes and a shorter card.
    static let weeksShown = 20

    var filter: ContributionFilter = .all
    private let goals: [GoalSummary]
    private let calendar: Calendar = {
        var calendar = Calendar.current
        calendar.firstWeekday = 1   // Sunday
        return calendar
    }()

    init(goals: [GoalSummary]) {
        self.goals = goals
    }

    // MARK: - Filters

    var filters: [ContributionFilter] { [.all] + goals.map { .goal($0.id) } }

    func title(for filter: ContributionFilter) -> String {
        switch filter {
        case .all: "All"
        case .goal(let id): goals.first { $0.id == id }?.shortName ?? "Goal"
        }
    }

    var caption: String { "Last \(Self.weeksShown) weeks" }

    // MARK: - Grid

    /// `weeksShown` columns of seven days, ending with the current week.
    var weeks: [[ContributionDay]] {
        let today = calendar.startOfDay(for: .now)
        let thisWeek = calendar.dateInterval(of: .weekOfYear, for: today)?.start ?? today
        let counts = activity
        return (0..<Self.weeksShown).reversed().map { weeksAgo in
            let weekStart = calendar.date(byAdding: .weekOfYear, value: -weeksAgo, to: thisWeek) ?? thisWeek
            return (0..<7).map { offset in
                let date = calendar.date(byAdding: .day, value: offset, to: weekStart) ?? weekStart
                let count = counts[date] ?? 0
                return ContributionDay(date: date, count: count, level: Self.level(for: count),
                                       isToday: date == today, isFuture: date > today)
            }
        }
    }

    var totalShown: Int { weeks.joined().map(\.count).reduce(0, +) }

    /// Maps a task count to the heat map's five shades.
    static func level(for count: Int) -> Int {
        switch count {
        case 0: 0
        case 1: 1
        case 2: 2
        case 3...4: 3
        default: 4
        }
    }

    private var activity: [Date: Int] {
        switch filter {
        case .all:
            goals.reduce(into: [:]) { result, goal in result.merge(goal.activity, uniquingKeysWith: +) }
        case .goal(let id):
            goals.first { $0.id == id }?.activity ?? [:]
        }
    }
}

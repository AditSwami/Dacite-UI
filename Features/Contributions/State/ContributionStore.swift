//
//  ContributionStore.swift
//  Dacite-UI
//
//  Builds the heat map: one column per week (Sunday on top, like GitHub), for all goals or one goal.
//  Holds the days the server sent; shades, "today" and "future" are worked out here, not stored on a day.
//

import Foundation
import Observation

@Observable @MainActor
final class ContributionStore {
    /// How many weeks the heat map shows. More weeks means smaller boxes and a shorter card.
    static let weeksShown = 20

    /// The goal whose contributions are shown; nil means all goals.
    var goalFilter: GoalSummary.ID?
    /// Days from the last fetch, as the server sent them.
    private(set) var days: [ContributionDay] = []
    /// Ready to show when the last fetch failed.
    private(set) var errorMessage: String?

    private let repo: ContributionRepository
    private let calendar: Calendar = {
        var calendar = Calendar.current
        calendar.firstWeekday = 1   // Sunday
        return calendar
    }()

    init(repo: ContributionRepository) {
        self.repo = repo
    }

    var caption: String { "Last \(Self.weeksShown) weeks" }

    // MARK: - Loading

    /// Fetches the days for `goalFilter`.
    func load() async {
        // TODO(Adit): fetch from the Sunday that starts the first column (see `weeks`) to today:
        // `repo.all(from:to:)` when `goalFilter` is nil, else `repo.goal(_:from:to:)` (needs the goal's
        // backend id, an Int). Put the result's `heatmap` in `days` and clear `errorMessage`. On failure
        // set `errorMessage` with `ErrorMessages.text(for:in:)`; a 401 means UserStore.signOut(reason:).
    }

    // MARK: - Grid

    /// `weeksShown` columns of seven days, ending with the current week. Days the server
    /// didn't send (such as future days this week) count 0.
    var weeks: [[ContributionDay]] {
        let today = calendar.startOfDay(for: .now)
        let thisWeek = calendar.dateInterval(of: .weekOfYear, for: today)?.start ?? today
        let counts = Dictionary(days.map { ($0.date, $0.count) }, uniquingKeysWith: +)
        return (0..<Self.weeksShown).reversed().map { weeksAgo in
            let weekStart = calendar.date(byAdding: .weekOfYear, value: -weeksAgo, to: thisWeek) ?? thisWeek
            return (0..<7).map { offset in
                let date = calendar.date(byAdding: .day, value: offset, to: weekStart) ?? weekStart
                return ContributionDay(date: date, count: counts[date] ?? 0)
            }
        }
    }

    var totalShown: Int { weeks.joined().map(\.count).reduce(0, +) }

    func isToday(_ day: ContributionDay) -> Bool { calendar.isDateInToday(day.date) }

    func isFuture(_ day: ContributionDay) -> Bool { day.date > calendar.startOfDay(for: .now) }

    /// How dark a day's square is, 0–4.
    func level(_ day: ContributionDay) -> Int { Self.level(for: day.count) }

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
}

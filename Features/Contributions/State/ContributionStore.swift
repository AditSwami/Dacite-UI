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
    var goalFilter: Goal.ID?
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
    
    
    // How many days the Weekly Report for Goals Shows
    private let goalMapRange = 7

    init(repo: ContributionRepository) {
        self.repo = repo
    }

    // MARK: - Loading

    /// Fetches the days for `goalFilter`.
    func load() async {
        guard let range = getDateRange(weeks: Self.weeksShown) else { return }
        do {
            days = try await repo.all(from: range.start, to: range.end).heatmap
            errorMessage = nil
        } catch {
            errorMessage = ErrorMessages.text(for: error, in: .general)
        }
    }

    // MARK: - Grid

    /// Whole weeks ending with the current one, Sunday to Saturday, so every column of the grid is full.
    func getDateRange(weeks: Int) -> (start: Date, end: Date)? {
        guard let sunday = calendar.dateInterval(of: .weekOfYear, for: .now)?.start,
              let start = calendar.date(byAdding: .day, value: -7 * (weeks - 1), to: sunday),
              let end = calendar.date(byAdding: .day, value: 6, to: sunday) else { return nil }
        return (start, end)
    }

    /// True for today's square, which the grid outlines.
    func isToday(_ day: ContributionDay) -> Bool { calendar.isDateInToday(day.date) }

    /// True for days after today, which the grid fades.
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

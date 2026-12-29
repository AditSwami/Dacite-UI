//
//  ContributionStore.swift
//  Dacite-UI
//
//  Builds the heat map: one column per week (Sunday on top, like GitHub), for all goals or one goal.
//  Holds the days the server sent; shades, "today" and "future" are worked out here, not stored on a day.
//  Also holds the Review tab's week graph: the same daily counts, one week at a time.
//

import Foundation
import Observation

@Observable @MainActor
final class ContributionStore {
    /// How many weeks the heat map shows. More weeks means smaller boxes and a shorter card.
    static let weeksShown = 20
    /// How many weeks Review can be swiped through, counting this one.
    static let reviewWeeksShown = 52
    /// How many days a goal's progress line covers, counting today.
    static let goalDaysShown = 60
    /// Review's graph is at least this many tasks tall, so a one-task day doesn't fill it.
    static let reviewMinimumScale = 5
    /// Every week Review can show, oldest first: 0 is this week, -1 the one before.
    /// Ends at 0, so a future week can never be reached.
    static let reviewWeeks = Array((1 - reviewWeeksShown)...0)

    /// The goal whose contributions are shown; nil means all goals.
    var goalFilter: Goal.ID?
    /// Days from the last fetch, as the server sent them.
    private(set) var days: [ContributionDay] = []
    /// Ready to show when the last fetch failed.
    private(set) var errorMessage: String?

    /// Days for each goal that has been opened, up to today. A goal that isn't here hasn't loaded.
    private(set) var goalDays: [Goal.ID: [ContributionDay]] = [:]

    /// The week Review is showing, one of `reviewWeeks`.
    var reviewWeek = 0
    /// Days for each week Review has fetched, across all goals. A week that isn't here hasn't loaded.
    private(set) var reviewDays: [Int: [ContributionDay]] = [:]
    /// Ready to show when Review's last fetch failed.
    private(set) var reviewErrorMessage: String?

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

    /// Fetches one goal's days for the line under its title.
    func loadGoalDays(for goalID: Goal.ID) async {
        let today = calendar.startOfDay(for: .now)
        guard let start = calendar.date(byAdding: .day, value: 1 - Self.goalDaysShown, to: today) else { return }
        do {
            goalDays[goalID] = try await repo.goal(goalID, from: start, to: today).heatmap
        } catch {
            // TODO(Adit): expose a message with ErrorMessages.text(for:in:), sign out on a 401, and ignore the
            // cancellation thrown when the user leaves the page early. Until then a failed fetch shows no line.
        }
    }

    // MARK: - Adding

    /// Adds newly completed tasks to every loaded set of days: the heat map, the goal's line and Review.
    func addLog(_ log: ContributionDay, for goalID: Goal.ID) {
        days = Self.adding(log, to: days)
        goalDays[goalID] = goalDays[goalID].map { Self.adding(log, to: $0) }
        reviewDays = reviewDays.mapValues { Self.adding(log, to: $0) }
    }

    /// The days with the log's count added to its date; unchanged if they don't cover that date.
    private static func adding(_ log: ContributionDay, to days: [ContributionDay]) -> [ContributionDay] {
        days.map { $0.date == log.date ? ContributionDay(date: $0.date, count: $0.count + log.count) : $0 }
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

    // MARK: - Review

    /// First and last day of the week Review is showing, shown under its title.
    var reviewPeriod: ClosedRange<Date> { reviewPeriod(of: reviewWeek) }

    /// First and last day of one of `reviewWeeks`.
    func reviewPeriod(of week: Int) -> ClosedRange<Date> {
        // TODO(Adit): decide which week the review covers (this Sun–Sat week, the last full week,
        // or the last 7 days) and return its first and last day. Placeholder: Sun–Sat weeks.
        let thisWeek = calendar.dateInterval(of: .weekOfYear, for: .now)?.start ?? .now
        let firstDay = calendar.date(byAdding: .day, value: 7 * week, to: thisWeek) ?? thisWeek
        let lastDay = calendar.date(byAdding: .day, value: 6, to: firstDay) ?? firstDay
        return firstDay...lastDay
    }

    /// Tasks completed in one of `reviewWeeks`; nil until it has loaded.
    func reviewTotal(of week: Int) -> Int? { reviewDays[week]?.map(\.count).reduce(0, +) }

    /// Tasks completed on the busiest day of one of `reviewWeeks`; 0 when there are none or it hasn't loaded.
    func reviewPeak(of week: Int) -> Int { reviewDays[week]?.map(\.count).max() ?? 0 }

    /// Everything the Review layouts show about one of `reviewWeeks`.
    func weekReview(of week: Int) -> WeekReview {
        // TODO(Adit): replace the sample with the week fetched from the backend, and decide the rules (what
        // counts as up/down, which goals need work, how the current unfinished week compares, the headline
        // and advice wording).
        WeekReview.sample(week: week, firstDay: reviewPeriod(of: week).lowerBound)
    }

    /// Fetches the week Review is showing.
    func loadReviewWeek() async {
        let week = reviewWeek
        let period = reviewPeriod(of: week)
        do {
            reviewDays[week] = try await repo.all(from: period.lowerBound, to: period.upperBound).heatmap
            reviewErrorMessage = nil
        } catch {
            // TODO(Adit): set `reviewErrorMessage` with ErrorMessages.text(for:in:), sign out on a 401, and
            // ignore the cancellation thrown when the user swipes on before a week has loaded.
            // Until then a failed week just shows no bars.
        }
    }
}

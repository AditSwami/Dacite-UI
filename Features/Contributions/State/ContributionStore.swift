//
//  ContributionStore.swift
//  Dacite-UI
//
//  Builds the heat map: one column per week (Sunday on top, like GitHub), for all goals or one goal.
//  Holds the days the server sent; shades, "today" and "future" are worked out here, not stored on a day.
//  Also loads the Review tab's weeks; `ContributionStore+Review` works out what they show.
//  `ContributionStore+Trend` adds the days up by week for the Profile tab.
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
    /// How many weeks the Profile tab's trend graph shows, counting this one.
    static let trendWeeksShown = 12
    /// Every week Review can show, oldest first: 0 is this week, -1 the one before.
    /// Ends at 0, so a future week can never be reached.
    static let reviewWeeks = Array((1 - reviewWeeksShown)...0)

    /// The goal whose contributions are shown; nil means all goals.
    var goalFilter: Goal.ID?
    /// Days from the last fetch, as the server sent them.
    private(set) var days: [ContributionDay] = []
    /// Every task ever completed, not only in the loaded days; nil until loaded.
    private(set) var completedTotal: Int?
    /// Ready to show when the last fetch failed.
    private(set) var errorMessage: String?

    /// Days for each goal that has been opened, up to today. A goal that isn't here hasn't loaded.
    private(set) var goalDays: [Goal.ID: [ContributionDay]] = [:]

    /// The week Review is showing, one of `reviewWeeks`.
    var reviewWeek = 0 {
        didSet { if reviewWeek != oldValue { reviewDay = nil } }
    }
    /// Start of the day picked on Review's graph; nil shows the whole week.
    private(set) var reviewDay: Date?
    /// What the server sent for each week Review has fetched. A week that isn't here hasn't loaded.
    private(set) var reviews: [Int: ReviewLog] = [:]
    /// Ready to show when the shown week couldn't be fetched.
    private(set) var reviewErrorMessage: String?

    /// Goes up at each reset, so a reply to the last account's request is recognised and dropped.
    private var reviewGeneration = 0

    private let repo: ContributionRepository
    /// Weeks start on Sunday, here and in `ContributionStore+Review`.
    let calendar: Calendar = {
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
            let map = try await repo.all(from: range.start, to: range.end)
            days = map.heatmap
            completedTotal = map.total
            errorMessage = nil
        } catch let error as APIError where error.isCancelled {
            // The user left the screen before the answer came: keep what's there.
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

    // MARK: - Sign out

    /// Forgets everything, so the next user starts empty.
    func reset() {
        goalFilter = nil
        days = []
        completedTotal = nil
        errorMessage = nil
        goalDays = [:]
        resetReview()
    }

    // MARK: - Adding

    /// Adds newly completed tasks to the all-time count and the loaded days: the heat map and the goal's line.
    /// Review isn't changed here: it's fetched again whenever it's shown.
    func addLog(_ log: ContributionDay, for goalID: Goal.ID) {
        completedTotal = completedTotal.map { $0 + log.count }
        days = Self.adding(log, to: days)
        goalDays[goalID] = goalDays[goalID].map { Self.adding(log, to: $0) }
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

    /// First and last day, Sunday to Saturday, of one of `reviewWeeks`.
    func reviewPeriod(of week: Int) -> ClosedRange<Date> {
        let thisWeek = calendar.dateInterval(of: .weekOfYear, for: .now)?.start ?? .now
        let firstDay = calendar.date(byAdding: .day, value: 7 * week, to: thisWeek) ?? thisWeek
        let lastDay = calendar.date(byAdding: .day, value: 6, to: firstDay) ?? firstDay
        return firstDay...lastDay
    }

    /// Picks a day of the shown week. The same day again, or nil, goes back to the week; a future day does nothing.
    func selectReviewDay(_ date: Date?) {
        guard let date else {
            reviewDay = nil
            return
        }
        let day = calendar.startOfDay(for: date)
        guard day <= calendar.startOfDay(for: .now) else { return }
        reviewDay = reviewDay == day ? nil : day
    }

    /// Forgets the fetched weeks and goes back to this week, so the next account never sees this one's.
    func resetReview() {
        reviewGeneration += 1
        reviewWeek = 0
        reviewDay = nil
        reviews = [:]
        reviewErrorMessage = nil
    }

    /// Fetches the week Review is showing, then the week before if it isn't loaded, so swiping back is instant.
    func loadReviewWeek() async {
        let week = reviewWeek
        let generation = reviewGeneration
        // A new week may have started since the day was picked.
        if let day = reviewDay, !reviewPeriod.contains(day) { reviewDay = nil }
        reviewErrorMessage = nil   // a retry, or another week than the one that failed
        do {
            try await fetchReview(of: week)
        } catch {
            // Cancelled means the user swiped on or left. A retry can also outlive the week it was for.
            if !Task.isCancelled, week == reviewWeek, generation == reviewGeneration {
                reviewErrorMessage = ErrorMessages.text(for: error, in: .general)
            }
            return
        }
        let before = week - 1
        guard generation == reviewGeneration,
              Self.reviewWeeks.contains(before), weekReview(of: before) == nil else { return }
        try? await fetchReview(of: before)   // a failure stays silent: it's fetched again once shown
    }

    /// Fetches one of `reviewWeeks`, along with the counts for the week before it.
    private func fetchReview(of week: Int) async throws {
        let start = reviewPeriod(of: week).lowerBound
        guard let end = calendar.date(byAdding: .day, value: 7, to: start),
              let previousStart = calendar.date(byAdding: .day, value: -7, to: start) else { return }
        let generation = reviewGeneration
        let log = try await repo.review(from: start, to: end, comparedFrom: previousStart)
        guard generation == reviewGeneration else { return }
        reviews[week] = log
    }
}

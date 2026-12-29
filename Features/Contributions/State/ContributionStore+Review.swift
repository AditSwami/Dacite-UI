//
//  ContributionStore+Review.swift
//  Dacite-UI
//
//  Works out what the Review tab shows about a fetched week: the daily average and how it moved,
//  the graph's days, the goals (including which one needs work), and the view of a single picked day.
//

import Foundation

extension ContributionStore {
    /// Everything the Review page shows about one of `reviewWeeks`; nil until it has loaded.
    func weekReview(of week: Int) -> WeekReview? {
        let firstDay = reviewPeriod(of: week).lowerBound
        // Weeks are kept by how long ago they were, so once a new week starts an old reply no longer fits.
        guard let log = reviews[week], calendar.isDate(log.start, inSameDayAs: firstDay) else { return nil }

        let counted = daysCounted(in: week, from: firstDay)
        let days = contributionDays(of: log, from: firstDay)
        // The picked day is only among the days of its own week.
        let selected = days.first { $0.date == reviewDay }
        let goals = selected.map { goalReviews(of: log, on: $0.date) }
            ?? goalReviews(of: log, week: week, daysCounted: counted)
        let largest = goals.map { max($0.count, $0.previousCount ?? 0) }.max() ?? 0

        let average = Double(log.total) / Double(counted)

        return WeekReview(average: Int(average.rounded()),
                          exactAverage: average,
                          selectedDay: selected,
                          changePercent: changePercent(of: log, week: week, daysCounted: counted),
                          busiestCount: days.map(\.count).max() ?? 0,
                          days: days,
                          goals: goals,
                          hasGoals: !log.goals.isEmpty,
                          scale: max(1, largest))
    }

    /// How many days the week's average is over: all 7, or the days so far (today too) for this week.
    private func daysCounted(in week: Int, from firstDay: Date) -> Int {
        guard week == 0 else { return 7 }
        let today = calendar.startOfDay(for: .now)
        let sinceStart = calendar.dateComponents([.day], from: firstDay, to: today).day ?? 6
        return min(max(sinceStart + 1, 1), 7)
    }

    /// The week's seven days, each with the tasks finished on it by the phone's calendar.
    private func contributionDays(of log: ReviewLog, from firstDay: Date) -> [ContributionDay] {
        let tasks = log.goals.flatMap(\.tasks)
        return (0..<7).map { offset in
            let date = calendar.date(byAdding: .day, value: offset, to: firstDay) ?? firstDay
            return ContributionDay(date: date,
                                   count: tasks.count { calendar.isDate($0.completionTime, inSameDayAs: date) })
        }
    }

    /// How the daily average moved from the week before, in percent. Nil when it didn't, when there's nothing
    /// to compare with, and while this week has nothing finished yet.
    private func changePercent(of log: ReviewLog, week: Int, daysCounted: Int) -> Int? {
        guard log.previousTotal > 0, week < 0 || log.total > 0 else { return nil }
        let average = Double(log.total) / Double(daysCounted)
        let previousAverage = Double(log.previousTotal) / 7
        let percent = Int(((average - previousAverage) / previousAverage * 100).rounded())
        return percent == 0 ? nil : percent
    }

    /// The goals in the server's order. A past week leaves out goals with nothing in either week, because the
    /// server lists every active goal, even ones newer than that week.
    private func goalReviews(of log: ReviewLog, week: Int, daysCounted: Int) -> [GoalReview] {
        let shown = week == 0 ? log.goals : log.goals.filter { $0.count > 0 || $0.previousCount > 0 }
        let weakest = week < 0 || log.total > 0 ? goalNeedingWork(in: shown, daysCounted: daysCounted) : nil
        return shown.map { goal in
            goalReview(of: goal, count: goal.count, previousCount: goal.previousCount,
                       needsWork: goal.gid == weakest, tasks: goal.tasks)
        }
    }

    /// Only the goals with tasks finished on one day, with just those tasks. Nothing is compared.
    private func goalReviews(of log: ReviewLog, on day: Date) -> [GoalReview] {
        log.goals.compactMap { goal in
            let tasks = goal.tasks.filter { calendar.isDate($0.completionTime, inSameDayAs: day) }
            guard !tasks.isEmpty else { return nil }
            return goalReview(of: goal, count: tasks.count, previousCount: nil, needsWork: false, tasks: tasks)
        }
    }

    /// One goal as the page shows it, with names filled in for what the server no longer has.
    private func goalReview(of goal: GoalLog, count: Int, previousCount: Int?, needsWork: Bool,
                            tasks: [TaskLog]) -> GoalReview {
        GoalReview(id: goal.gid,
                   title: goal.title ?? "Deleted goal",
                   count: count,
                   previousCount: previousCount,
                   needsWork: needsWork,
                   tasks: tasks.map { task in
                       CompletedTask(id: task.tid, gid: goal.gid, title: task.title ?? "Finished task",
                                     completedAt: task.completionTime)
                   })
    }

    /// The goal furthest behind its week before, at the same rate per day; the first one on a tie.
    /// Nil when none is behind.
    private func goalNeedingWork(in goals: [GoalLog], daysCounted: Int) -> Int? {
        // In sevenths of a task, so ties are exact.
        func shortfall(_ goal: GoalLog) -> Int { goal.previousCount * daysCounted - goal.count * 7 }
        return goals.filter { shortfall($0) > 0 }.max { shortfall($0) < shortfall($1) }?.gid
    }
}

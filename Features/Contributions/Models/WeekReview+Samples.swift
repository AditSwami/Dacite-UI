//
//  WeekReview+Samples.swift
//  Dacite-UI
//
//  Made-up weeks for comparing Review layouts, until the backend's numbers are wired in.
//  Nothing here is real data. Every number is counted from the listed tasks, so they always agree.
//

import Foundation

extension WeekReview {
    /// `week` is 0 for this week, -1 for the one before; `firstDay` is that week's first day.
    static func sample(week: Int, firstDay: Date) -> WeekReview {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let sinceStart = calendar.dateComponents([.day], from: firstDay, to: today).day ?? 6
        // This week isn't over: nothing may be dated after today.
        let lastOffset = week == 0 ? min(max(sinceStart, 0), 6) : 6
        let previousFirstDay = calendar.date(byAdding: .day, value: -7, to: firstDay) ?? firstDay

        let tasks = sampleTasks(week: week, firstDay: firstDay, lastOffset: lastOffset)
        let previous = sampleTasks(week: week - 1, firstDay: previousFirstDay, lastOffset: 6)

        let days: [ContributionDay] = (0..<7).map { offset in
            let date = calendar.date(byAdding: .day, value: offset, to: firstDay) ?? firstDay
            return ContributionDay(date: date, count: tasks.filter { $0.completedAt == date }.count)
        }
        let goals: [GoalReview] = sampleGoals.map { goal in
            let done = tasks.filter { $0.gid == goal.id }
            let before = previous.filter { $0.gid == goal.id }.count
            return GoalReview(id: goal.id, title: goal.title, count: done.count, previousCount: before,
                              trend: sampleTrend(Double(done.count - before)),
                              needsWork: done.isEmpty || done.count < before, tasks: done)
        }

        let average = Double(tasks.count) / Double(lastOffset + 1)
        let previousAverage = Double(previous.count) / 7
        let change = average - previousAverage
        let trend = sampleTrend(change)
        let weakest = goals.filter { $0.needsWork }.min { $0.count < $1.count }?.title
        let busiest = days.map { $0.count }.max() ?? 0
        let largest = goals.map { max($0.count, $0.previousCount) }.max() ?? 0

        return WeekReview(average: average, previousAverage: previousAverage, change: change, trend: trend,
                          total: tasks.count, previousTotal: previous.count, busiestCount: busiest,
                          days: days, goals: goals, tasks: tasks,
                          headline: sampleHeadline(trend), advice: sampleAdvice(trend, goal: weakest),
                          scale: max(1, largest))
    }

    private static func sampleTrend(_ change: Double) -> ReviewTrend {
        if abs(change) < 0.1 { return .steady }
        return change > 0 ? .up : .down
    }

    private static func sampleHeadline(_ trend: ReviewTrend) -> String {
        switch trend {
        case .up: return "You’re picking up speed"
        case .steady: return "You’re holding steady"
        case .down: return "You’re slowing down"
        }
    }

    private static func sampleAdvice(_ trend: ReviewTrend, goal: String?) -> String {
        guard let goal else {
            switch trend {
            case .up: return "Keep it going at this pace."
            case .steady: return "One more task a day would move you up."
            case .down: return "Time to ramp up. Start with one small task."
            }
        }
        switch trend {
        case .up: return "Keep it going, and give \(goal) some time."
        case .steady: return "Give \(goal) some time to move up."
        case .down: return "Time to ramp up. Start with one task for \(goal)."
        }
    }

    /// One made-up week's finished tasks, newest first. The four sample weeks repeat going back.
    private static func sampleTasks(week: Int, firstDay: Date, lastOffset: Int) -> [CompletedTask] {
        let rows = sampleWeeks[abs(week) % sampleWeeks.count]
        let tasks: [CompletedTask] = rows.enumerated().map { index, row in
            let offset = min(row.day, lastOffset)
            let date = Calendar.current.date(byAdding: .day, value: offset, to: firstDay) ?? firstDay
            // Newer weeks and later days get higher ids.
            return CompletedTask(id: 1000 + week * 16 + index, gid: row.gid, title: row.title, completedAt: date)
        }
        return Array(tasks.reversed())
    }
}

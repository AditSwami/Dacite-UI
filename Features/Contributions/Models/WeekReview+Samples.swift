//
//  WeekReview+Samples.swift
//  Dacite-UI
//
//  Made-up weeks for the Review tab, until the backend's numbers are wired in.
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
        // Only one goal is marked: the one that dropped furthest below the week before.
        let drops: [(id: Int, drop: Int)] = sampleGoals.map { goal in
            (id: goal.id, drop: previous.filter { $0.gid == goal.id }.count - tasks.filter { $0.gid == goal.id }.count)
        }
        let weakest = drops.filter { $0.drop > 0 }.max { $0.drop < $1.drop }?.id
        let goals: [GoalReview] = sampleGoals.map { goal in
            let done = tasks.filter { $0.gid == goal.id }
            let before = previous.filter { $0.gid == goal.id }.count
            return GoalReview(id: goal.id, title: goal.title, count: done.count, previousCount: before,
                              needsWork: goal.id == weakest, tasks: done)
        }

        let average = Double(tasks.count) / Double(lastOffset + 1)
        let previousAverage = Double(previous.count) / 7
        let percent = previousAverage > 0 ? Int(((average - previousAverage) / previousAverage * 100).rounded()) : 0
        let busiest = days.map { $0.count }.max() ?? 0
        let largest = goals.map { max($0.count, $0.previousCount) }.max() ?? 0

        return WeekReview(average: Int(average.rounded()), changePercent: percent == 0 ? nil : percent,
                          busiestCount: busiest, days: days, goals: goals, scale: max(1, largest))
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

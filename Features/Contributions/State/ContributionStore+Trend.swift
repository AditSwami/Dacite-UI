//
//  ContributionStore+Trend.swift
//  Dacite-UI
//
//  Works out what the Profile tab's trend graph shows from the loaded days: each week's total,
//  the busiest week, and which weeks are named by their month.
//

import Foundation

extension ContributionStore {
    /// The last `trendWeeksShown` weeks, Sunday to Saturday, oldest first; empty until the days have loaded.
    var weekTotals: [WeekTotal] {
        guard !days.isEmpty, let thisWeek = calendar.dateInterval(of: .weekOfYear, for: .now)?.start else { return [] }
        return (0..<Self.trendWeeksShown).reversed().compactMap { weeksAgo in
            guard let start = calendar.date(byAdding: .day, value: -7 * weeksAgo, to: thisWeek),
                  let end = calendar.date(byAdding: .day, value: 7, to: start) else { return nil }
            let inWeek = days.filter { $0.date >= start && $0.date < end }
            return WeekTotal(start: start, count: inWeek.reduce(0) { $0 + $1.count })
        }
    }

    /// Tasks in the busiest of those weeks.
    var trendPeak: Int { weekTotals.map(\.count).max() ?? 0 }

    /// The weeks named under the graph: each one holding the 1st of a month, and the oldest week
    /// when the next name is far enough away to leave room for its own.
    var trendMonthWeeks: [Date] {
        let weeks = weekTotals.map(\.start)
        let firsts = weeks.indices.filter { holdsFirstOfMonth(weeks[$0]) }
        var named = firsts.map { weeks[$0] }
        if let oldest = weeks.first, firsts.first.map({ $0 >= 2 }) ?? true { named.insert(oldest, at: 0) }
        return named
    }

    /// The month a week is named by: the one that starts in it, else the one it begins in.
    func trendMonth(of weekStart: Date) -> Date {
        guard holdsFirstOfMonth(weekStart) else { return weekStart }
        return calendar.date(byAdding: .day, value: 6, to: weekStart) ?? weekStart
    }

    private func holdsFirstOfMonth(_ weekStart: Date) -> Bool {
        (0..<7).contains { offset in
            calendar.date(byAdding: .day, value: offset, to: weekStart)
                .map { calendar.component(.day, from: $0) == 1 } ?? false
        }
    }
}

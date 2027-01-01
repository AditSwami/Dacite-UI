//
//  Date+Days.swift
//  Dacite-UI
//

import Foundation

extension Date {
    /// The start of the day `offset` days from today (negative for the past).
    static func daysFromToday(_ offset: Int, calendar: Calendar = .current) -> Date {
        let today = calendar.startOfDay(for: .now)
        return calendar.date(byAdding: .day, value: offset, to: today) ?? today
    }

    /// The last second of this date's day. A due date counts until then, so it's what the server is sent.
    func endOfDay(calendar: Calendar = .current) -> Date {
        let start = calendar.startOfDay(for: self)
        let nextDay = calendar.date(byAdding: .day, value: 1, to: start)
        return nextDay.flatMap { calendar.date(byAdding: .second, value: -1, to: $0) } ?? self
    }
}

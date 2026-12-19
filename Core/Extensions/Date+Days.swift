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
}

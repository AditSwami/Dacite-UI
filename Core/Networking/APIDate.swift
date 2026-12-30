//
//  APIDate.swift
//  Dacite-UI
//
//  Reads the date formats the backend sends.
//

import Foundation

/// FastAPI sends Python dates (handled first) and datetimes: microseconds, and sometimes no time zone
/// (`2026-12-17T22:50:01.123456`). Apple's ISO 8601 parser wants at most milliseconds
/// and a zone, so trim the fraction and assume UTC when the zone is missing.
enum APIDate {
    private static let formatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    /// Python `date` values (`2026-12-19`) have no time: read them as the start of that day here.
    private static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.timeZone = .current
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    /// Matches the digits past milliseconds. Built once: `parse` runs for every date in every answer.
    private static let extraDigits = #/(\.\d{3})\d+/#

    static func parse(_ text: String) -> Date? {
        if text.count == 10, let day = dayFormatter.date(from: text) { return day }
        var value = text
        value = value.replacing(extraDigits) { String($0.output.1) }
        let hasZone = value.hasSuffix("Z") || value.range(of: #"[+-]\d{2}:?\d{2}$"#, options: .regularExpression) != nil
        if !hasZone { value += "Z" }
        if !value.contains(".") {
            value = value.replacingOccurrences(of: #"(\d{2}:\d{2}:\d{2})"#, with: "$1.000", options: .regularExpression)
        }
        return formatter.date(from: value)
    }
}

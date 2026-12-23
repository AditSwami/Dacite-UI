//
//  ReviewStore.swift
//  Dacite-UI
//
//  The weekly review: which days it covers. Its stats and questions come later.
//

import Foundation
import Observation

@Observable @MainActor
final class ReviewStore {
    /// First and last day the review covers, shown under the "Review" title.
    var period: ClosedRange<Date> {
        // TODO(Adit): decide which week the review covers (this Sun–Sat week, the last full week,
        // or the last 7 days) and return its first and last day. Placeholder: this Sun–Sat week.
        let calendar = Calendar.current
        let week = calendar.dateInterval(of: .weekOfYear, for: .now) ?? DateInterval(start: .now, duration: 0)
        let lastDay = calendar.date(byAdding: .day, value: 6, to: week.start) ?? week.start
        return week.start...lastDay
    }
}

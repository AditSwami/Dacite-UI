//
//  WeekGraph.swift
//  Dacite-UI
//
//  One week of the review: a bar for each day, read against the number of tasks on the left.
//

import Charts
import SwiftUI

struct WeekGraph: View {
    @Environment(ContributionStore.self) private var store
    /// One of `ContributionStore.reviewWeeks`.
    let week: Int

    var body: some View {
        let days = store.reviewDays[week] ?? []
        let marks = ContributionStore.reviewMinimumScale
        // Tasks between two numbers on the left: 1 on a quiet week, more on a busy one, so no bar passes the top one.
        let step = max(1, Int((Double(days.map(\.count).max() ?? 0) / Double(marks)).rounded(.up)))
        Chart(days) { day in
            BarMark(x: .value("Day", day.date, unit: .day), y: .value("Tasks", day.count), width: .fixed(20))
                .foregroundStyle(Theme.accent)
                .clipShape(.rect(cornerRadius: 4))
                .accessibilityLabel(Text(day.date, format: .dateTime.weekday(.wide)))
                .accessibilityValue(day.count == 1 ? "1 task" : "\(day.count) tasks")
        }
        .chartXScale(domain: xDomain)
        // One step taller than the top number, so the gap above it matches the gap between numbers.
        .chartYScale(domain: 0...(step * (marks + 1)))
        .chartYAxis {
            AxisMarks(position: .leading, values: (0...marks).map { $0 * step }) { _ in
                AxisValueLabel()
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(Theme.textSecondary)
            }
        }
        .chartXAxis {
            AxisMarks(values: .stride(by: .day)) { _ in
                AxisValueLabel(format: .dateTime.weekday(.narrow), centered: true)
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
            }
        }
        .frame(height: 164)
    }

    /// Midnight to midnight around the whole week, so every day has its slot even before it loads.
    private var xDomain: ClosedRange<Date> {
        let period = store.reviewPeriod(of: week)
        let end = Calendar.current.date(byAdding: .day, value: 1, to: period.upperBound) ?? period.upperBound
        return period.lowerBound...end
    }
}

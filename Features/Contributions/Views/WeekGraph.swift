//
//  WeekGraph.swift
//  Dacite-UI
//
//  One week of the review: how many tasks were completed, and a bar for each day.
//

import Charts
import SwiftUI

struct WeekGraph: View {
    @Environment(ContributionStore.self) private var store
    /// One of `ContributionStore.reviewWeeks`.
    let week: Int

    var body: some View {
        let days = store.reviewDays[week] ?? []
        let total = store.reviewTotal(of: week)
        VStack(alignment: .leading, spacing: 32) {   // leaves room for the tallest bar’s count
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(total.map { "\($0)" } ?? "–")
                    .font(.title.bold())
                    .monospacedDigit()
                    .foregroundStyle(Theme.textPrimary)
                Text(total == 1 ? "task completed" : "tasks completed")
                    .font(.subheadline)
                    .foregroundStyle(Theme.textSecondary)
            }
            .accessibilityElement(children: .combine)

            Chart(days) { day in
                BarMark(x: .value("Day", day.date, unit: .day), y: .value("Tasks", day.count), width: .fixed(20))
                    .foregroundStyle(Theme.accent)
                    .clipShape(.rect(topLeadingRadius: 4, topTrailingRadius: 4))
                    .accessibilityLabel(Text(day.date, format: .dateTime.weekday(.wide)))
                    .accessibilityValue(day.count == 1 ? "1 task" : "\(day.count) tasks")
                    .annotation(position: .top, spacing: 4) {
                        if day.count > 0 {
                            Text(day.count, format: .number)
                                .font(.caption)
                                .monospacedDigit()
                                .foregroundStyle(Theme.textSecondary)
                        }
                    }
            }
            .chartXScale(domain: xDomain)
            .chartYScale(domain: 0...max(ContributionStore.reviewMinimumScale, days.map(\.count).max() ?? 0))
            .chartYAxis(.hidden)
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) { _ in
                    AxisValueLabel(format: .dateTime.weekday(.narrow), centered: true)
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                }
            }
            .frame(height: 140)
        }
    }

    /// Midnight to midnight around the whole week, so every day has its slot even before it loads.
    private var xDomain: ClosedRange<Date> {
        let period = store.reviewPeriod(of: week)
        let end = Calendar.current.date(byAdding: .day, value: 1, to: period.upperBound) ?? period.upperBound
        return period.lowerBound...end
    }
}

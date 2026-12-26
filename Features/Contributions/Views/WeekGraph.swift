//
//  WeekGraph.swift
//  Dacite-UI
//
//  One week of the review: a bar for each day, with only the busiest day's number of tasks on the left.
//

import Charts
import SwiftUI

struct WeekGraph: View {
    @Environment(ContributionStore.self) private var store
    /// One of `ContributionStore.reviewWeeks`.
    let week: Int

    var body: some View {
        let days = store.reviewDays[week] ?? []
        let peak = store.reviewPeak(of: week)
        let height = max(peak, ContributionStore.reviewMinimumScale)
        Chart(days) { day in
            BarMark(x: .value("Day", day.date, unit: .day), y: .value("Tasks", day.count), width: .fixed(20))
                .foregroundStyle(Theme.accent)
                .clipShape(.rect(cornerRadius: 4))
                .accessibilityLabel(Text(day.date, format: .dateTime.weekday(.wide)))
                .accessibilityValue(day.count == 1 ? "1 task" : "\(day.count) tasks")
        }
        .chartXScale(domain: xDomain)
        // A little taller than the tallest bar, so it doesn't touch the top of the card.
        .chartYScale(domain: 0...(height + max(1, height / 5)))
        .chartYAxis {
            AxisMarks(position: .leading, values: peak > 0 ? [peak] : []) { _ in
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

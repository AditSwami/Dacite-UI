//
//  TrendCard.swift
//  Dacite-UI
//
//  The Profile tab's trend graph: one bar per week, this week brightest, with only the busiest week's
//  number of tasks on the left and month names underneath.
//

import Charts
import SwiftUI

struct TrendCard: View {
    @Environment(ContributionStore.self) private var store

    var body: some View {
        Group {
            if store.days.isEmpty, let message = store.errorMessage {
                MessageLabel(text: message).font(.footnote)
            } else if store.days.isEmpty {
                ProgressView()
            } else {
                graph(store.weekTotals, peak: store.trendPeak)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 110)
    }

    private func graph(_ weeks: [WeekTotal], peak: Int) -> some View {
        Chart(weeks) { week in
            BarMark(x: .value("Week", week.start, unit: .weekOfYear, calendar: store.calendar),
                    y: .value("Tasks", week.count), width: .fixed(16))
                .foregroundStyle(Theme.accent.opacity(week.id == weeks.last?.id ? 1 : 0.45))
                .clipShape(.rect(cornerRadius: 4))
                .accessibilityLabel(Text("Week of \(week.start.formatted(.dateTime.month(.wide).day()))"))
                .accessibilityValue(week.count == 1 ? "1 task" : "\(week.count) tasks")
        }
        // A little taller than the tallest bar; at least 1, so twelve empty weeks still make a graph.
        .chartYScale(domain: 0...(Double(max(peak, 1)) * 1.15))
        .chartYAxis {
            AxisMarks(position: .leading, values: peak > 0 ? [peak] : []) { _ in
                AxisValueLabel()
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(Theme.textSecondary)
            }
        }
        .chartXAxis {
            AxisMarks(values: store.trendMonthWeeks) { value in
                AxisValueLabel(anchor: .topLeading, collisionResolution: .disabled) {
                    if let week = value.as(Date.self) {
                        Text(store.trendMonth(of: week), format: .dateTime.month(.abbreviated))
                            .font(.caption)
                            .foregroundStyle(Theme.textSecondary)
                            .fixedSize()
                    }
                }
            }
        }
    }
}

//
//  WeekGraph.swift
//  Dacite-UI
//
//  One week of the review: a bar for each day, the busiest day's count on the left and a dashed line
//  at the daily average. Tapping a day's column picks it.
//

import Charts
import SwiftUI

struct WeekGraph: View {
    /// Never changes with the data: the bars are scaled to fit it.
    private static let height: CGFloat = 110

    /// The week's days; empty until they have loaded.
    let days: [ContributionDay]
    /// Tasks on the busiest day, which fills the graph. The one number on the left.
    let peak: Int
    /// Tasks per day, unrounded.
    let average: Double
    /// The picked day; the other bars turn grey.
    let selectedDay: Date?
    /// First and last day of the week.
    let period: ClosedRange<Date>
    /// Called with the tapped day, or nil for a tap beside the days.
    let onSelect: (Date?) -> Void

    var body: some View {
        Chart {
            ForEach(days) { day in
                BarMark(x: .value("Day", day.date, unit: .day), y: .value("Tasks", day.count), width: .fixed(20))
                    .foregroundStyle(selectedDay == nil || selectedDay == day.date ? Theme.accent : Theme.textTertiary)
                    .clipShape(.rect(cornerRadius: 4))
            }
            if average > 0 {
                RuleMark(y: .value("Average", average))
                    .foregroundStyle(Theme.textSecondary)
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 3]))
            }
        }
        .chartXScale(domain: xDomain)
        .chartYScale(domain: 0...max(peak, 1))
        .chartYAxis {
            AxisMarks(position: .leading, values: peak > 0 ? [peak] : []) { _ in
                AxisValueLabel()
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(Theme.textSecondary)
            }
            // On the other side, so it can never sit on top of the busiest day's number.
            AxisMarks(position: .trailing, values: average > 0 ? [average] : []) { _ in
                AxisValueLabel { Text("avg") }
                    .font(.caption)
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
        .chartOverlay { chart in
            GeometryReader { geometry in
                // A tap, not a drag, so swiping weeks and scrolling still work from on top of the graph.
                Color.clear
                    .contentShape(.rect)
                    .onTapGesture { location in onSelect(day(at: location, chart, geometry)) }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)   // larger day letters run into each other
        .frame(height: Self.height)
        .padding(.top, 6)   // room for the number level with the tallest bar
        .accessibilityRepresentation {
            HStack {
                ForEach(days) { day in
                    Button { onSelect(day.date) } label: { Text(day.date, format: .dateTime.weekday(.wide)) }
                        .accessibilityValue(day.count == 1 ? "1 task" : "\(day.count) tasks")
                        .accessibilityAddTraits(selectedDay == day.date ? .isSelected : [])
                }
            }
        }
    }

    /// The day whose full-height column holds the tap.
    private func day(at location: CGPoint, _ chart: ChartProxy, _ geometry: GeometryProxy) -> Date? {
        guard let plotFrame = chart.plotFrame else { return nil }
        let plot = geometry[plotFrame]
        guard (plot.minX..<plot.maxX).contains(location.x) else { return nil }
        return chart.value(atX: location.x - plot.minX)
    }

    /// Midnight to midnight around the whole week, so every day has its slot even before it loads.
    private var xDomain: ClosedRange<Date> {
        let end = Calendar.current.date(byAdding: .day, value: 1, to: period.upperBound) ?? period.upperBound
        return period.lowerBound...end
    }
}

//
//  GoalProgressLine.swift
//  Dacite-UI
//
//  A small line under a goal's title: tasks completed for it each day, up to today, with no axes.
//  Busy days are bright and quiet ones fade out. The line runs on a little past both ends, fading away.
//  Fetches its days when it appears.
//

import Charts
import SwiftUI

struct GoalProgressLine: View {
    @Environment(ContributionStore.self) private var store
    let goalID: Goal.ID

    /// Also the space kept around the line, so the chart doesn't cut it off at its edges.
    private let lineWidth: CGFloat = 2.5
    /// How far the line runs on past each end to fade away, in days. Real days are never faded.
    private let tailDays = 6

    var body: some View {
        let days = store.goalDays[goalID] ?? []
        let line = withTails(days)
        let fade = Double(tailDays) / Double(max(1, days.count - 1 + 2 * tailDays))   // each tail's share of the width
        Chart(line) { day in
            LineMark(x: .value("Day", day.date), y: .value("Tasks", day.count))
                .foregroundStyle(.linearGradient(colors: [Theme.accent, Theme.accent.opacity(0.35)],
                                                 startPoint: .top, endPoint: .bottom))
                .lineStyle(StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
                .alignsMarkStylesWithPlotArea()   // fades by height in the graph, not in the line's own bounds
                .accessibilityLabel(Text(day.date, format: .dateTime.month(.wide).day()))
                .accessibilityValue(day.count == 1 ? "1 task" : "\(day.count) tasks")
                .accessibilityHidden(!days.contains(day))
        }
        // At least one task tall, so a goal with nothing done yet is a flat line along the bottom.
        .chartYScale(domain: 0...max(1, days.map(\.count).max() ?? 0), range: .plotDimension(padding: lineWidth))
        .chartXScale(domain: (line.first?.date ?? .now)...(line.last?.date ?? .now), range: .plotDimension(padding: lineWidth))
        .chartXAxis(.hidden)
        .chartYAxis(.hidden)
        .frame(height: 64)
        .mask {
            LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: fade),
                                   .init(color: .black, location: 1 - fade), .init(color: .clear, location: 1)],
                           startPoint: .leading, endPoint: .trailing)
        }
        .task(id: goalID) { await store.loadGoalDays(for: goalID) }
    }

    /// The days plus a point past each end at the same height, only there to be faded.
    private func withTails(_ days: [ContributionDay]) -> [ContributionDay] {
        guard let first = days.first, let last = days.last,
              let start = Calendar.current.date(byAdding: .day, value: -tailDays, to: first.date),
              let end = Calendar.current.date(byAdding: .day, value: tailDays, to: last.date) else { return days }
        return [ContributionDay(date: start, count: first.count)] + days + [ContributionDay(date: end, count: last.count)]
    }
}

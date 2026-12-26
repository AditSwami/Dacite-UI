//
//  GoalProgressLine.swift
//  Dacite-UI
//
//  A small line under a goal's title: tasks completed for it each day, up to today, with no axes.
//  Busy days are bright and quiet ones fade out. Fetches its days when it appears.
//

import Charts
import SwiftUI

struct GoalProgressLine: View {
    @Environment(ContributionStore.self) private var store
    let goalID: Goal.ID

    /// Also the space kept around the line, so the chart doesn't cut it off at its edges.
    private let lineWidth: CGFloat = 2.5

    var body: some View {
        let days = store.goalDays[goalID] ?? []
        Chart(days) { day in
            LineMark(x: .value("Day", day.date), y: .value("Tasks", day.count))
                .foregroundStyle(.linearGradient(colors: [Theme.accent, Theme.accent.opacity(0.35)],
                                                 startPoint: .top, endPoint: .bottom))
                .lineStyle(StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
                .alignsMarkStylesWithPlotArea()   // fades by height in the graph, not in the line's own bounds
                .accessibilityLabel(Text(day.date, format: .dateTime.month(.wide).day()))
                .accessibilityValue(day.count == 1 ? "1 task" : "\(day.count) tasks")
        }
        // At least one task tall, so a goal with nothing done yet is a flat line along the bottom.
        .chartYScale(domain: 0...max(1, days.map(\.count).max() ?? 0), range: .plotDimension(padding: lineWidth))
        .chartXScale(domain: (days.first?.date ?? .now)...(days.last?.date ?? .now), range: .plotDimension(padding: lineWidth))
        .chartXAxis(.hidden)
        .chartYAxis(.hidden)
        .frame(height: 64)
        .task(id: goalID) { await store.loadGoalDays(for: goalID) }
    }
}

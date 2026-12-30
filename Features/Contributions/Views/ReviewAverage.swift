//
//  ReviewAverage.swift
//  Dacite-UI
//
//  The week at a glance, like Screen Time: the daily average and how it moved.
//  With a day picked on the graph, that day's count instead.
//

import SwiftUI

struct ReviewAverage: View {
    let review: WeekReview

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(review.selectedDay == nil ? "Daily average" : "Tasks completed")
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(number, format: .number)
                    .font(.largeTitle.bold())
                    .monospacedDigit()
                    .foregroundStyle(Theme.textPrimary)
                    .accessibilityLabel(number == 1 ? "1 task" : "\(number) tasks")
                // The percentage compares weeks, so it has no place beside one day.
                if review.selectedDay == nil, let percent = review.changePercent {
                    ReviewChange(percent: percent)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var number: Int { review.selectedDay?.count ?? review.average }
}

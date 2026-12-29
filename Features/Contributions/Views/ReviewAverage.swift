//
//  ReviewAverage.swift
//  Dacite-UI
//
//  The week at a glance, like Screen Time: the daily average and how it moved.
//

import SwiftUI

struct ReviewAverage: View {
    let review: WeekReview

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Daily average")
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(review.average, format: .number)
                    .font(.largeTitle.bold())
                    .monospacedDigit()
                    .foregroundStyle(Theme.textPrimary)
                    .accessibilityLabel(review.average == 1 ? "1 task" : "\(review.average) tasks")
                if let percent = review.changePercent {
                    ReviewChange(percent: percent)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

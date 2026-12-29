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
            Text("\(review.average.formatted(.number.precision(.fractionLength(1)))) tasks")
                .font(.largeTitle.bold())
                .monospacedDigit()
                .foregroundStyle(Theme.textPrimary)
            ReviewChange(change: review.change, trend: review.trend)
        }
        .accessibilityElement(children: .combine)
    }
}

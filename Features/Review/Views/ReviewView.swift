//
//  ReviewView.swift
//  Dacite-UI
//
//  The Review tab. Native large-title nav bar with the review's date range as its subtitle.
//  The review itself isn't built yet.
//

import SwiftUI

struct ReviewView: View {
    @Environment(ReviewStore.self) private var review

    var body: some View {
        NavigationStack {
            ContentUnavailableView("Weekly Review", systemImage: "chart.line.uptrend.xyaxis",
                                   description: Text("This screen isn’t built yet."))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Theme.background)
                .navigationTitle("Review")
                .navigationBarTitleDisplayMode(.large)
                .toolbar {
                    // Same subtitle style as Today: readable under the large title, aligned with it.
                    ToolbarItem(placement: .largeSubtitle) {
                        Text(review.period.lowerBound..<review.period.upperBound,
                             format: .interval.month(.wide).day())
                            .font(.headline)
                            .foregroundStyle(Theme.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
        }
    }
}

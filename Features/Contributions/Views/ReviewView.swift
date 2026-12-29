//
//  ReviewView.swift
//  Dacite-UI
//
//  The Review tab: one week to a page, swiped between.
//  Native large-title nav bar with the week's dates as its subtitle.
//

import SwiftUI

struct ReviewView: View {
    @Environment(ContributionStore.self) private var store

    var body: some View {
        NavigationStack {
            ReviewPager { review, week in WeekReviewPage(review: review, week: week) }
                .navigationTitle("Review")
                .navigationBarTitleDisplayMode(.large)
                .toolbar {
                    // Same subtitle style as Today: readable under the large title, aligned with it.
                    ToolbarItem(placement: .largeSubtitle) {
                        Text(store.reviewPeriod.lowerBound..<store.reviewPeriod.upperBound,
                             format: .interval.month(.wide).day())
                            .font(.headline)
                            .foregroundStyle(Theme.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .task(id: store.reviewWeek) { await store.loadReviewWeek() }
        }
    }
}

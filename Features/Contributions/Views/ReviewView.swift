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
                // Under the small title once scrolled, so swiping there still says which week it is.
                .navigationSubtitle(Text(period, format: .interval.month(.wide).day()))
                .toolbar {
                    // Same subtitle style as Today: readable under the large title, aligned with it.
                    ToolbarItem(placement: .largeSubtitle) {
                        Text(period, format: .interval.month(.wide).day())
                            .font(.headline)
                            .foregroundStyle(Theme.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .task(id: store.reviewWeek) { await store.loadReviewWeek() }
        }
    }

    /// The shown week's days, in the form the date-interval format takes.
    private var period: Range<Date> { store.reviewPeriod.lowerBound..<store.reviewPeriod.upperBound }
}

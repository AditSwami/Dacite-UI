//
//  ReviewView.swift
//  Dacite-UI
//
//  The Review tab: one week to a page, swiped between.
//  Small centred title with the week's dates, or the picked day, under it. Not a large title: the bar
//  only follows the page that was open first, so on other weeks it never collapsed and covered the cards.
//

import SwiftUI

struct ReviewView: View {
    @Environment(ContributionStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase
    /// False while another tab shows: the view stays alive then, but shouldn't fetch.
    @State private var isOnScreen = false

    var body: some View {
        NavigationStack {
            ReviewPager { review, week in WeekReviewPage(review: review, week: week) }
                .navigationTitle("Review")
                .navigationBarTitleDisplayMode(.inline)
                .navigationSubtitle(subtitle)
                .task(id: store.reviewWeek) { await store.loadReviewWeek() }
                // `task` doesn't run again when the app comes back, and by then it may be another day or week.
                .onChange(of: scenePhase) { old, _ in
                    if old == .background && isOnScreen {
                        Task { await store.loadReviewWeek() }
                    }
                }
                .onAppear { isOnScreen = true }
                // Coming back to the tab starts on the whole week.
                .onDisappear {
                    isOnScreen = false
                    store.selectReviewDay(nil)
                }
        }
    }

    private var subtitle: Text {
        if let day = store.reviewDay {
            Text(day, format: .dateTime.weekday(.wide).month(.wide).day())
        } else {
            Text(period, format: .interval.month(.wide).day())
        }
    }

    /// The shown week's days, in the form the date-interval format takes.
    private var period: Range<Date> { store.reviewPeriod.lowerBound..<store.reviewPeriod.upperBound }
}

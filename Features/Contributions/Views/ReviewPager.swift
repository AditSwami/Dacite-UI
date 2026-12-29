//
//  ReviewPager.swift
//  Dacite-UI
//
//  Swipe whole Review pages between weeks: right for the previous one, left for the next.
//  Ends at this week. The caller says what a loaded week's page shows.
//

import SwiftUI

struct ReviewPager<Content: View>: View {
    @Environment(ContributionStore.self) private var store
    @ViewBuilder let content: (WeekReview, Int) -> Content

    var body: some View {
        @Bindable var store = store
        TabView(selection: $store.reviewWeek) {
            ForEach(ContributionStore.reviewWeeks, id: \.self) { week in
                page(of: week)
                    .tag(week)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .background(Theme.background)
    }

    @ViewBuilder private func page(of week: Int) -> some View {
        let review = store.weekReview(of: week)
        if let review, review.hasGoals {
            content(review, week)
                // Set here because a page reached by swiping otherwise gets a narrower right margin.
                .contentMargins(.horizontal, 16, for: .scrollContent)
        } else {
            ReviewPlaceholder(week: week, isLoaded: review != nil)
        }
    }
}

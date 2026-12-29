//
//  ReviewPager.swift
//  Dacite-UI
//
//  Swipe whole Review pages between weeks: right for the previous one, left for the next.
//  Ends at this week. Each layout says what a week's page shows.
//

import SwiftUI

struct ReviewPager<Content: View>: View {
    @Environment(ContributionStore.self) private var store
    @ViewBuilder let content: (WeekReview, Int) -> Content

    var body: some View {
        @Bindable var store = store
        TabView(selection: $store.reviewWeek) {
            ForEach(ContributionStore.reviewWeeks, id: \.self) { week in
                content(store.weekReview(of: week), week)
                    // Set here because a page reached by swiping otherwise gets a narrower right margin.
                    .contentMargins(.horizontal, 16, for: .scrollContent)
                    .tag(week)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .background(Theme.background)
    }
}

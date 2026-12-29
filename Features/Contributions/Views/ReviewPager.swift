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
        // Not a paged TabView: that skipped weeks and stopped between pages once a page was scrolled down.
        ScrollView(.horizontal) {
            LazyHStack(spacing: 0) {
                ForEach(ContributionStore.reviewWeeks, id: \.self) { week in
                    page(of: week)
                        .containerRelativeFrame(.horizontal)
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.paging)
        .scrollPosition(id: shownWeek)
        .defaultScrollAnchor(.trailing)   // this week is the last page
        .scrollIndicators(.hidden)
        .background(Theme.background)
    }

    /// The store's week, as the optional a scroll position needs.
    private var shownWeek: Binding<Int?> {
        Binding(get: { store.reviewWeek },
                set: { week in
                    if let week { store.reviewWeek = week }
                })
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

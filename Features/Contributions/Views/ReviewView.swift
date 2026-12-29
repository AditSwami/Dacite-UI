//
//  ReviewView.swift
//  Dacite-UI
//
//  The Review tab: a week of contributions at a time. Native large-title nav bar with the week's dates
//  as its subtitle, then its completed tasks; swiping them changes the week. The rest isn't built yet.
//

import SwiftUI

struct ReviewView: View {
    @Environment(ContributionStore.self) private var store

    var body: some View {
        NavigationStack {
            List {
                Section {
                    WeekPager()
                        .listRowInsets(EdgeInsets())
                } header: {
                    SectionHeader(title: "Weekly Contributions")
                }
                .daciteRows()
            }
            .daciteListStyle()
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

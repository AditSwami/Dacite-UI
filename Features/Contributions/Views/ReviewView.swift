//
//  ReviewView.swift
//  Dacite-UI
//
//  The Review tab: one week at a time, in one of three candidate layouts (or the current graph).
//  Native large-title nav bar with the week's dates as its subtitle; swiping changes the week.
//

import SwiftUI

struct ReviewView: View {
    @Environment(ContributionStore.self) private var store
    @State private var selection = Option.summary

    private enum Option: String, CaseIterable {
        case summary, story, compare, current
        var title: String { rawValue.capitalized }
    }

    var body: some View {
        NavigationStack {
            layout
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
                // Temporary: remove once a layout is chosen.
                .safeAreaInset(edge: .bottom) {
                    VStack(spacing: 8) {
                        if selection != .current {
                            Text("Sample data, not your real tasks")
                                .font(.caption)
                                .foregroundStyle(Theme.textSecondary)
                        }
                        Picker("Layout", selection: $selection) {
                            ForEach(Option.allCases, id: \.self) { option in
                                Text(option.title).tag(option)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Theme.background)
                }
        }
    }

    @ViewBuilder private var layout: some View {
        switch selection {
        case .summary:
            ReviewPager { review, week in ReviewSummaryLayout(review: review, week: week) }
        case .story:
            ReviewPager { review, _ in ReviewStoryLayout(review: review) }
        case .compare:
            ReviewPager { review, _ in ReviewCompareLayout(review: review) }
        case .current:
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
        }
    }
}

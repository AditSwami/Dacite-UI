//
//  WeekPager.swift
//  Dacite-UI
//
//  Swipe between weeks: right for the previous one, left for the next. This week is the last page,
//  so swiping past it only nudges the graph, with a thud, and it springs back.
//

import SwiftUI

struct WeekPager: View {
    @Environment(ContributionStore.self) private var store
    /// How far the finger has pulled past this week, in points.
    @State private var overscroll: CGFloat = 0

    /// How much of the system's stretch is cancelled: 0 is the usual rubber band, 1 doesn't move at all.
    private let stiffness: CGFloat = 0.8
    /// How far past the end counts as hitting it, so settling on this week never thuds.
    private let bumpDistance: CGFloat = 12

    var body: some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: 0) {
                ForEach(ContributionStore.reviewWeeks, id: \.self) { week in
                    WeekGraph(days: store.reviewDays[week] ?? [], peak: store.reviewPeak(of: week),
                              period: store.reviewPeriod(of: week))
                        .padding([.horizontal, .bottom], 16)   // the graph leaves its own space on top
                        .containerRelativeFrame(.horizontal)
                }
            }
            .scrollTargetLayout()
            .offset(x: overscroll * stiffness)
        }
        .scrollTargetBehavior(.viewAligned(limitBehavior: .alwaysByOne))   // one week per swipe, however fast
        .scrollPosition(id: selection)
        .defaultScrollAnchor(.trailing)
        .scrollIndicators(.hidden)
        .onScrollGeometryChange(for: CGFloat.self) { scroll in
            max(0, scroll.contentOffset.x + scroll.containerSize.width - scroll.contentSize.width)
        } action: { _, distance in
            overscroll = distance
        }
        .sensoryFeedback(.impact(weight: .heavy), trigger: overscroll > bumpDistance) { _, hit in hit }
    }

    private var selection: Binding<Int?> {
        Binding { store.reviewWeek } set: { if let week = $0 { store.reviewWeek = week } }
    }
}

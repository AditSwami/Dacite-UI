//
//  WeekReview.swift
//  Dacite-UI
//
//  Everything the Review tab shows about one week, already worked out.
//

import Foundation

struct WeekReview: Hashable {
    /// Tasks per day.
    let average: Double
    let previousAverage: Double
    /// `average` minus `previousAverage`.
    let change: Double
    let trend: ReviewTrend
    let total: Int
    let previousTotal: Int
    /// Tasks on the busiest day.
    let busiestCount: Int
    let days: [ContributionDay]
    let goals: [GoalReview]
    /// Newest first.
    let tasks: [CompletedTask]
    let headline: String
    let advice: String
    /// The largest goal count of either week, at least 1: the full length of a goal's bar.
    let scale: Int
}

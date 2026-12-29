//
//  WeekReview.swift
//  Dacite-UI
//
//  Everything the Review tab shows about one week, already worked out.
//

import Foundation

struct WeekReview: Hashable {
    /// Tasks per day, as a whole number.
    let average: Int
    /// How the daily average moved from the week before, in percent: above zero is up.
    /// Nil when it didn't move or the week before had no tasks.
    let changePercent: Int?
    /// Tasks on the busiest day.
    let busiestCount: Int
    let days: [ContributionDay]
    let goals: [GoalReview]
    /// False when the server listed no goals at all. `goals` can be empty without this: a quiet past week.
    let hasGoals: Bool
    /// The largest goal count of either week, at least 1: the full length of a goal's bar.
    let scale: Int
}

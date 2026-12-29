//
//  ReviewLog.swift
//  Dacite-UI
//
//  The reply from GET /logs/review: one week's finished tasks by goal, with the week before's counts.
//

import Foundation

/// Matches the backend's `PublicReview`. Both periods include their first instant and stop short of their last:
/// the week before is `previousStart` up to `start`, the week itself `start` up to `end`.
struct ReviewLog: Decodable, Hashable {
    let previousStart: Date
    let start: Date
    let end: Date
    /// Tasks finished from `start` up to `end`, across every goal.
    let total: Int
    /// Tasks finished the week before.
    let previousTotal: Int
    /// Every active goal, and any other goal with a task finished in either week.
    let goals: [GoalLog]
}

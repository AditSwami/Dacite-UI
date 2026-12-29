//
//  GoalLog.swift
//  Dacite-UI
//
//  One goal in the reply from GET /logs/review.
//

import Foundation

/// Matches the backend's `GoalReview`.
struct GoalLog: Decodable, Hashable {
    let gid: Int
    /// Nil once the goal is deleted.
    let title: String?
    let count: Int
    let previousCount: Int
    /// The week's finished tasks, newest first. The week before comes only as `previousCount`.
    let tasks: [TaskLog]
}

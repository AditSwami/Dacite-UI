//
//  GoalReview.swift
//  Dacite-UI
//
//  One goal's week: what got done, compared with the week before.
//

import Foundation

struct GoalReview: Identifiable, Hashable {
    /// The goal's id.
    let id: Int
    let title: String
    let count: Int
    let previousCount: Int
    let trend: ReviewTrend
    let needsWork: Bool
    let tasks: [CompletedTask]
}

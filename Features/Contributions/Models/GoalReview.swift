//
//  GoalReview.swift
//  Dacite-UI
//
//  One goal's week, compared with the week before, or one day of it.
//

import Foundation

struct GoalReview: Identifiable, Hashable {
    /// The goal's id.
    let id: Int
    let title: String
    let count: Int
    /// Nil when showing a single day, which isn't compared.
    let previousCount: Int?
    let needsWork: Bool
    let tasks: [CompletedTask]
}

//
//  Goal.swift
//  Dacite-UI
//
//  Created by Adit Swami on 12/19/26.
//
//  A goal as the Today screen shows it, with its day-by-day activity.
//

import Foundation

struct GoalSummary: Identifiable, Hashable {
    let id: UUID
    let title: String
    /// One or two words for chips ("Dacite", "Yoopa").
    let shortName: String
    let done: Int
    let total: Int
    let due: Date
    /// When the goal finishes at its current pace.
    let projectedFinish: Date
    /// Tasks completed per day, keyed by the start of that day.
    var isOnPace: Bool { projectedFinish <= due }
}

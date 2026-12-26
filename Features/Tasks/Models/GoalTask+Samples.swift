//
//  GoalTask+Samples.swift
//  Dacite-UI
//
//  Made-up tasks, only ever shown behind frosted glass when there are no real ones.
//

import Foundation

extension GoalTask {
    static let samples = ["Run three miles", "Review ten flashcards"].enumerated().map { index, title in
        GoalTask(id: -1 - index, gid: -1, title: title, deadline: .now, description: nil, status: false, createdAt: .now)
    }
}

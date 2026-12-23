//
//  Goal+Samples.swift
//  Dacite-UI
//
//  Made-up goals, only ever shown behind frosted glass when there are no real ones.
//

import Foundation

extension Goal {
    static let samples = ["Run a half marathon"].enumerated().map { index, title in
        Goal(id: -1 - index, title: title, description: "", deadline: .now, status: .active, createdAt: .now, updatedAt: .now)
    }
}

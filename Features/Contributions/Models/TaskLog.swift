//
//  TaskLog.swift
//  Dacite-UI
//
//  One finished task in the reply from GET /logs/review.
//

import Foundation

/// Matches the backend's `CompletedTask`.
struct TaskLog: Decodable, Hashable {
    let tid: Int
    /// Nil for tasks finished before the server kept titles.
    let title: String?
    let completionTime: Date
}

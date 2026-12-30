//
//  CompletedTask.swift
//  Dacite-UI
//
//  One finished task, as the Review tab lists it.
//

import Foundation

struct CompletedTask: Identifiable, Hashable {
    /// The task's id on the backend.
    let id: Int
    let gid: Int
    let title: String
    let completedAt: Date
}

//
//  RemovedTask.swift
//  Dacite-UI
//
//  A task that was just completed or deleted, kept so it can be put back.
//

import Foundation

struct RemovedTask: Identifiable, Hashable {
    /// Its own id, not the task's: undoing and removing the same task again makes a new one.
    let id = UUID()
    let task: GoalTask
    let removal: TaskRemoval
    /// The server is being told to delete it, so it's too late to undo.
    var isSending = false
    /// The server is being told to undo it.
    var isUndoing = false
    /// The time left to undo it. Cancelling ends that time early.
    var wait: Task<Void, Error>?
    /// The request that completed it, so undoing can wait for its answer. Nil for a deletion.
    var completion: Task<ContributionDay, Error>?

    var canUndo: Bool { !isSending && !isUndoing }
}

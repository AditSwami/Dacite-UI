//
//  InboxItem.swift
//  Dacite-UI
//

import Foundation

/// A suggested task waiting for the user to accept or dismiss it.
struct InboxItem: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let detail: String
    let due: Date
    /// Short name of the goal the task would be added to.
    let goalName: String
}

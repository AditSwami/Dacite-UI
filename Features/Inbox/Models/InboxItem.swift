//
//  InboxItem.swift
//  Dacite-UI
//
//  A suggested task waiting for the user to accept or dismiss it, exactly as the backend sends it, and as
//  it wants it back to accept it (`MessagePublic`).
//

import Foundation

struct InboxItem: Identifiable, Hashable, Codable {
    let id: Int
    /// The goal the task would be added to.
    let gid: Int
    var title: String
    var description: String
    var deadline: Date
    /// When the suggestion arrived.
    let createdAt: Date
    /// When the user read it; nil means unread.
    var read: Date?

    var isUnread: Bool { read == nil }
}

//
//  InboxItem.swift
//  Dacite-UI
//
//  A suggested task waiting for the user to accept or dismiss it, exactly as the backend sends it (`MessagePublic`).
//

import Foundation

struct InboxItem: Identifiable, Hashable, Decodable {
    let id: Int
    /// The goal the task would be added to.
    let gid: Int
    let title: String
    let description: String
    let deadline: Date
    /// When the suggestion arrived.
    let createdAt: Date
    /// When the user read it; nil means unread.
    let read: Date?

    var isUnread: Bool { read == nil }
}

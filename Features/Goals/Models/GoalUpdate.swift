//
//  GoalUpdate.swift
//  Dacite-UI
//
//  The body of PUT /goals/update. The backend requires a description key and accepts null to leave it unchanged.
//

import Foundation

struct GoalUpdate: Encodable {
    let id: Int
    var title: String?
    var description: String?
    var deadline: Date?
    var status: GoalStatus?

    private enum CodingKeys: String, CodingKey {
        case id, title, description, deadline, status
    }

    func encode(to encoder: Encoder) throws {
        var body = encoder.container(keyedBy: CodingKeys.self)
        try body.encode(id, forKey: .id)
        try body.encodeIfPresent(title, forKey: .title)
        try body.encode(description, forKey: .description)
        try body.encodeIfPresent(deadline, forKey: .deadline)
        try body.encodeIfPresent(status, forKey: .status)
    }
}

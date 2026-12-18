//
//  Model.swift
//  Dacite-UI
//
//  Created by Adit Swami on 12/17/26.
//

import Foundation

struct User: Codable, Identifiable, Hashable{
    let id: UUID
    let access_token: String
    var username: String
    let created_at: Date
    var updated_at: Date
}

//
//  InboxCreate.swift
//  Dacite-UI
//
//  Created by Adit Swami on 12/28/26.
//
import Foundation

struct InboxCreate: Hashable, Codable {
    let gid: Int
    let title: String
    let description: String
    let deadline: Date
}

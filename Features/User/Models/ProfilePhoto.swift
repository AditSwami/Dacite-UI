//
//  ProfilePhoto.swift
//  Dacite-UI
//
//  The profile photo as JSON: the reply from /users/photo and the body of its PUT. The JPEG travels as base64.
//

import Foundation

struct ProfilePhoto: Codable {
    /// Nil when the user has no photo.
    let photo: Data?
}

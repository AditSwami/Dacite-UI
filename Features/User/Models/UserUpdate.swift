//
//  UserUpdate.swift
//  Dacite-UI
//
//  The body of PUT /users/update. Nil fields are left out of the JSON, so the backend leaves them unchanged.
//

struct UserUpdate: Encodable {
    var username: String?
    var password: String?
}

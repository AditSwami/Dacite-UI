//
//  Credentials.swift
//  Dacite-UI
//
//  The body of POST /users/create and POST /users/login. Matches the backend's `UserCreate`.
//

struct Credentials: Encodable {
    let username: String
    let password: String
}

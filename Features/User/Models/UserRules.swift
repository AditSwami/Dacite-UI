//
//  UserRules.swift
//  Dacite-UI
//
//  Limits for usernames and passwords. Match Dacite/Users/Models.py (UserCreate, UserUpdate).
//

enum UserRules {
    static let usernameLength = 3...50
    static let passwordMinLength = 8

    static func isValidUsername(_ name: String) -> Bool {
        usernameLength.contains(name.count)
    }
}

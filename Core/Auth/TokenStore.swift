//
//  TokenStore.swift
//  Dacite-UI
//
//  Holds the access token for the current run of the app, in memory only.
//  Nothing is written to disk: every launch starts signed out, and the user
//  always comes from the backend.
//

import Foundation

final class TokenStore {
    private(set) var token: String?

    func save(_ token: String) { self.token = token }
    func clear() { token = nil }
}

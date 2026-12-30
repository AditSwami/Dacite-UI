//
//  TokenStore.swift
//  Dacite-UI
//
//  Holds the signed-in user's two tokens. The access token (1 hour) goes with every request and
//  lives in memory only. The refresh token (30 days) is kept in the Keychain, so it's still
//  there on the next launch. Every APIClient shares this class, so the renewal under way is kept here too.
//

import Foundation

final class TokenStore {
    private(set) var token: String?
    /// Nil when nobody has signed in on this device, or they signed out.
    var refreshToken: String? { keychain.read(Self.refreshAccount) }

    /// Goes up on every sign-out, so an answer to an earlier session's request can be told apart.
    private(set) var session = 0
    /// The token renewal under way, if any.
    var renewal: Task<Void, Error>?
    /// Called when the server no longer accepts the session.
    var onExpired: (() -> Void)?

    private let keychain = Keychain()
    private static let refreshAccount = "refreshToken"

    func save(_ token: String) { self.token = token }

    /// Nil removes the saved one, so a previous user's token never outlives a new sign-in.
    func save(refreshToken: String?) { keychain.save(refreshToken, for: Self.refreshAccount) }

    func clear() {
        token = nil
        save(refreshToken: nil)
        session += 1
        renewal = nil
    }

    func value(for kind: AuthToken) -> String? {
        switch kind {
        case .access: token
        case .refresh: refreshToken
        case .none: nil
        }
    }
}

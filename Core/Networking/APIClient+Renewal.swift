//
//  APIClient+Renewal.swift
//  Dacite-UI
//
//  Gets new tokens once the access token has expired, so the app can stay open past its hour.
//

import Foundation

extension APIClient {
    /// Renews with the refresh token. Requests that fail at the same time all wait for the same renewal.
    /// Calls `tokens.onExpired` if the server refuses the refresh token too; any other failure is only thrown.
    func renewTokens() async throws {
        if let renewal = tokens.renewal { return try await renewal.value }
        let session = tokens.session
        // Its own task: a caller that's cancelled doesn't take the renewal down with it.
        let renewal = Task {
            defer { if session == tokens.session { tokens.renewal = nil } }
            do {
                let new: SessionTokens = try await send("users/get", method: .post, auth: .refresh)
                guard session == tokens.session else { return }   // signed out meanwhile: don't bring them back
                tokens.save(new.accessToken)
                if let refreshToken = new.refreshToken { tokens.save(refreshToken: refreshToken) }
            } catch let error as APIError where error.isUnauthorized {
                if session == tokens.session { tokens.onExpired?() }
                throw error
            }
        }
        tokens.renewal = renewal
        try await renewal.value
    }
}

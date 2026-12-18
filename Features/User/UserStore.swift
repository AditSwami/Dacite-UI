//
//  UserStore.swift
//  Dacite-UI
//
//  Created by Adit Swami on 12/17/26.
//
//  The single source of truth for "who is signed in". Views read from it and call its
//  methods; only this class changes its properties.
//

import Foundation
import Observation

@Observable @MainActor
final class UserStore {
    enum Phase { case idle, loading, loaded, failed(Error) }

    private(set) var user: User?
    private(set) var phase: Phase = .idle
    private(set) var isSaving: Bool = false
    private(set) var saveError: Error?

    private let repo: UserRepository
    private let session: TokenStore

    init(repo: UserRepository, session: TokenStore) {
        self.repo = repo
        self.session = session
    }

    // MARK: - Derived state (the rules for what the UI shows live here, not in views)

    /// True while a sign-in or sign-up request is in flight.
    var isAuthenticating: Bool {
        if case .loading = phase { return user == nil }
        return false
    }

    var authErrorMessage: String? {
        if case .failed(let error) = phase, user == nil { return error.localizedDescription }
        return nil
    }

    // MARK: - Intents (the only code that changes state)

    func signIn(username: String, password: String) async {
        await authenticate { try await self.repo.signIn(username: username, password: password) }
    }

    func signUp(username: String, password: String) async {
        await authenticate { try await self.repo.signUp(username: username, password: password) }
    }

    func signOut() {
        session.clear()
        user = nil
        phase = .idle
        saveError = nil
    }

    func clearAuthError() {
        if case .failed = phase { phase = .idle }
    }

    func rename(to newName: String) async {
        guard var current = user else { return }
        let previous = current
        current.username = newName

        user = current                 // optimistic: show the new name right away
        isSaving = true
        saveError = nil
        defer { isSaving = false }

        do {
            let updated = try await repo.update(username: newName)   // the server's answer wins
            user = updated
        } catch let error as APIError where error.status == 401 {
            signOut()                  // token expired: back to the sign-in page
        } catch {
            user = previous            // roll back
            saveError = error
        }
    }

    private func authenticate(_ request: () async throws -> AuthResponse) async {
        phase = .loading
        do {
            let response = try await request()
            session.save(response.accessToken)
            user = response.user
            phase = .loaded
        } catch {
            phase = .failed(error)
        }
    }
}

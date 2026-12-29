//
//  UserStore.swift
//  Dacite-UI
//
//  The single source of truth for "who is signed in". Views read it and call its
//  methods; only this class changes its properties.
//

import Foundation
import Observation

@Observable @MainActor
final class UserStore {
    private(set) var user: User?
    /// True from launch until the saved session has been checked.
    private(set) var isRestoring = true
    private(set) var isAuthenticating = false
    private(set) var isSaving = false
    /// Ready-to-show text for the sign-in page. Nil when there's nothing to say.
    private(set) var authError: String?
    /// Ready-to-show text for the profile screen.
    private(set) var saveError: String?
    /// The signed-in user's totals for the Profile tab.
    /// Nil until they have loaded, so the tiles never show made-up zeros.
    private(set) var stats: UserStats?
    /// Ready to show when the last fetch of the totals failed.
    private(set) var statsError: String?
    /// Goes up with every fetch and sign-out, so only the newest answer for this user is kept.
    @ObservationIgnored private var statsRequest = 0
    /// Called after every sign-out, including the ones this store starts itself when the session has expired.
    @ObservationIgnored var onSignOut: (() -> Void)?

    private let repo: UserRepository
    private let session: TokenStore

    init(repo: UserRepository, session: TokenStore) {
        self.repo = repo
        self.session = session
        // Any request can find the session over; weak, because `session` is held here.
        session.onExpired = { [weak self] in self?.signOut(reason: ErrorMessages.sessionExpired) }
    }

    // MARK: - Sign in / sign up

    func submit(_ form: AuthForm) async {
        guard form.canSubmit, !isAuthenticating else { return }
        let username = form.trimmedUsername, password = form.password
        switch form.mode {
        case .signIn:
            await authenticate(.signIn) {
                try await self.repo.signIn(username: username, password: password)
            }
        case .signUp:
            await authenticate(.signUp) { try await self.repo.signUp(username: username, password: password) }
        }
    }

    func launchSignIn() async {
        defer { isRestoring = false }
        guard session.refreshToken != nil, !isAuthenticating else { return }
        isAuthenticating = true
        defer { isAuthenticating = false }
        do {
            let response = try await repo.refreshSession()
            session.save(response.accessToken)
            session.save(refreshToken: response.refreshToken)
            user = response.user
        } catch let error as APIError where error.isUnauthorized {
            signOut(reason: ErrorMessages.sessionExpired)
        } catch {
            authError = ErrorMessages.text(for: error, in: .general)
        }
    }

    func signOut(reason: String? = nil) {
        session.clear()
        user = nil
        saveError = nil
        stats = nil
        statsError = nil
        statsRequest += 1
        authError = reason
        onSignOut?()
    }

    func clearAuthError() { authError = nil }

    // MARK: - Profile

    /// A failed fetch keeps the numbers already shown.
    func loadStats() async {
        guard user != nil else { return }
        statsRequest += 1
        let request = statsRequest
        do {
            let loaded = try await repo.stats()
            guard request == statsRequest else { return }
            stats = loaded
            statsError = nil
        } catch let error as APIError where error.isCancelled {
            // The user left the screen before the answer came: keep what's there.
        } catch {
            guard request == statsRequest else { return }
            if (error as? APIError)?.isUnauthorized == true { return signOut(reason: ErrorMessages.sessionExpired) }
            statsError = ErrorMessages.text(for: error, in: .general)
        }
    }

    func canRename(to name: String) -> Bool {
        let name = name.trimmingCharacters(in: .whitespaces)
        return UserRules.isValidUsername(name) && name != user?.username && !isSaving
    }

    /// Shows the new name right away, then keeps whatever the server answers. True if it was saved.
    @discardableResult
    func rename(to newName: String) async -> Bool {
        let name = newName.trimmingCharacters(in: .whitespaces)
        guard canRename(to: name), var current = user else { return false }
        let previous = current
        current.username = name
        user = current
        isSaving = true
        saveError = nil
        defer { isSaving = false }

        do {
            user = try await repo.update(username: name)
            return true
        } catch let error as APIError where error.isUnauthorized {
            signOut(reason: ErrorMessages.sessionExpired)
        } catch {
            user = previous
            saveError = ErrorMessages.text(for: error, in: .updateProfile)
        }
        return false
    }

    func canChangePassword(_ form: PasswordForm) -> Bool { form.isValid && !isSaving }

    /// True if the server took the new password.
    func changePassword(_ form: PasswordForm) async -> Bool {
        guard canChangePassword(form) else { return false }
        isSaving = true
        saveError = nil
        defer { isSaving = false }
        do {
            user = try await repo.update(password: form.newPassword)
            return true
        } catch let error as APIError where error.isUnauthorized {
            signOut(reason: ErrorMessages.sessionExpired)
        } catch {
            saveError = ErrorMessages.text(for: error, in: .updateProfile)
        }
        return false
    }

    func clearSaveError() { saveError = nil }

    // MARK: - Private

    private func authenticate(_ context: ErrorContext, _ request: () async throws -> AuthResponse) async {
        isAuthenticating = true
        authError = nil
        defer { isAuthenticating = false }
        do {
            let response = try await request()
            session.save(response.accessToken)
            session.save(refreshToken: response.refreshToken)
            user = response.user
        } catch {
            authError = ErrorMessages.text(for: error, in: context)
        }
    }
}

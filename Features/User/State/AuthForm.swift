//
//  AuthForm.swift
//  Dacite-UI
//
//  What's typed on the sign-in page and the rules for it. AuthView only displays this;
//  UserStore takes it and talks to the server.
//

import Foundation
import Observation

@Observable @MainActor
final class AuthForm {
    enum Mode: String, CaseIterable, Identifiable {
        case signIn = "Sign In"
        case signUp = "Create Account"
        var id: Self { self }

        var title: String { self == .signIn ? "Welcome back" : "Create your account" }
        var subtitle: String {
            self == .signIn ? "Sign in to pick up today’s focus." : "One place for your goals and the tasks that move them."
        }
    }

    var mode: Mode = .signIn {
        didSet { confirmPassword = "" }
    }
    var username = ""
    var password = ""
    var confirmPassword = ""

    var trimmedUsername: String { username.trimmingCharacters(in: .whitespaces) }

    /// Shown under the fields while creating an account, before anything is sent.
    var validationHint: String? {
        guard mode == .signUp else { return nil }
        let min = UserRules.usernameLength.lowerBound
        if !trimmedUsername.isEmpty && trimmedUsername.count < min { return "Usernames need at least \(min) characters." }
        if trimmedUsername.count > UserRules.usernameLength.upperBound { return "Usernames can be up to \(UserRules.usernameLength.upperBound) characters." }
        if !password.isEmpty && password.count < UserRules.passwordMinLength {
            return "Passwords need at least \(UserRules.passwordMinLength) characters."
        }
        if !confirmPassword.isEmpty && confirmPassword != password { return "Passwords don’t match." }
        return nil
    }

    var canSubmit: Bool {
        switch mode {
        case .signIn:
            !trimmedUsername.isEmpty && !password.isEmpty
        case .signUp:
            UserRules.isValidUsername(trimmedUsername)
                && password.count >= UserRules.passwordMinLength
                && confirmPassword == password
        }
    }
}

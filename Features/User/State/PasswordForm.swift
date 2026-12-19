//
//  PasswordForm.swift
//  Dacite-UI
//
//  What's typed on the Change Password screen and the rules for it. UserStore sends it.
//

import Foundation
import Observation

@Observable @MainActor
final class PasswordForm {
    var newPassword = ""
    var confirmPassword = ""

    /// Shown under the fields before anything is sent. Nil when there's nothing to say.
    var validationHint: String? {
        if !newPassword.isEmpty && newPassword.count < UserRules.passwordMinLength {
            return "Passwords need at least \(UserRules.passwordMinLength) characters."
        }
        if !confirmPassword.isEmpty && confirmPassword != newPassword { return "Passwords don’t match." }
        return nil
    }

    var isValid: Bool {
        newPassword.count >= UserRules.passwordMinLength && confirmPassword == newPassword
    }
}

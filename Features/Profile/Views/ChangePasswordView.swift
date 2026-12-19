//
//  ChangePasswordView.swift
//  Dacite-UI
//
//  Set a new password. Save sends it through UserStore and closes the screen once the server accepts it.
//

import SwiftUI

struct ChangePasswordView: View {
    @Environment(UserStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var form = PasswordForm()

    var body: some View {
        Form {
            Section {
                SecureField("New password", text: $form.newPassword)
                    .textContentType(.newPassword)
                SecureField("Confirm new password", text: $form.confirmPassword)
                    .textContentType(.newPassword)
                    .submitLabel(.done)
                    .onSubmit(save)
            } footer: {
                if let error = store.saveError {
                    MessageLabel(text: error)
                } else {
                    MessageLabel(text: form.validationHint ?? "At least \(UserRules.passwordMinLength) characters.", kind: .hint)
                }
            }
            .daciteRows()
        }
        .daciteListStyle()
        .navigationTitle("Password")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                if store.isSaving {
                    ProgressView()
                } else {
                    Button("Save", action: save).disabled(!store.canChangePassword(form))
                }
            }
        }
        .onAppear(perform: store.clearSaveError)
    }

    private func save() {
        Task { if await store.changePassword(form) { dismiss() } }
    }
}

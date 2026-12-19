//
//  ChangeUsernameView.swift
//  Dacite-UI
//
//  Edit the username. Save sends it through UserStore and closes the screen once the server accepts it.
//

import SwiftUI

struct ChangeUsernameView: View {
    @Environment(UserStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    /// The text field's draft. UI-only until Save hands it to the store.
    @State private var draft = ""

    var body: some View {
        Form {
            Section {
                TextField("Username", text: $draft)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .textContentType(.username)
                    .submitLabel(.done)
                    .onSubmit(save)
            } footer: {
                if let error = store.saveError {
                    MessageLabel(text: error)
                } else {
                    MessageLabel(text: "\(UserRules.usernameLength.lowerBound)–\(UserRules.usernameLength.upperBound) characters.", kind: .hint)
                }
            }
            .daciteRows()
        }
        .daciteListStyle()
        .navigationTitle("Username")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                if store.isSaving {
                    ProgressView()
                } else {
                    Button("Save", action: save).disabled(!store.canRename(to: draft))
                }
            }
        }
        .onAppear {
            draft = store.user?.username ?? ""
            store.clearSaveError()
        }
    }

    private func save() {
        Task { if await store.rename(to: draft) { dismiss() } }
    }
}

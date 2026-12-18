//
//  ProfileView.swift
//  Dacite-UI
//
//  Shows the signed-in user and lets you rename them, so you can watch UserStore's
//  optimistic update and isSaving state in action.
//

import SwiftUI

struct ProfileView: View {
    @Environment(UserStore.self) private var store
    @State private var draftName = ""
    @State private var confirmingSignOut = false

    var body: some View {
        NavigationStack {
            Form {
                if let user = store.user {
                    Section {
                        HStack(spacing: 12) {
                            Text(user.username.prefix(1).uppercased())
                                .font(.headline)
                                .frame(width: 44, height: 44)
                                .background(Theme.raised, in: .circle)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(user.username).font(.headline)
                                Text("Member since \(user.createdAt.formatted(date: .abbreviated, time: .omitted))")
                                    .font(.footnote)
                                    .foregroundStyle(Theme.textSecondary)
                            }
                            Spacer()
                            if store.isSaving { ProgressView() }
                        }
                    }
                    .daciteRows()

                    Section {
                        TextField("Username", text: $draftName)
                            .autocorrectionDisabled()
                            .submitLabel(.done)
                            .onSubmit(save)
                        Button("Save Username", action: save)
                            .disabled(!canSave)
                    } header: {
                        Text("Account")
                    } footer: {
                        if let error = store.saveError {
                            Label(error.localizedDescription, systemImage: "exclamationmark.circle")
                                .foregroundStyle(Theme.bad)
                        }
                    }
                    .daciteRows()
                }

                Section {
                    Button("Sign Out", role: .destructive) { confirmingSignOut = true }
                        .confirmationDialog("Sign out of Dacite?", isPresented: $confirmingSignOut, titleVisibility: .visible) {
                            Button("Sign Out", role: .destructive) { store.signOut() }
                        }
                }
                .daciteRows()
            }
            .listSectionSpacing(20)
            .environment(\.defaultMinListRowHeight, 44)
            .daciteListStyle()
            .navigationTitle("Profile")
            // Keep the draft in step with the store (also after a rollback).
            .onChange(of: store.user?.username, initial: true) { _, name in
                draftName = name ?? ""
            }
        }
    }

    private var canSave: Bool {
        let name = draftName.trimmingCharacters(in: .whitespaces)
        return name.count >= 3 && name != store.user?.username && !store.isSaving
    }

    private func save() {
        guard canSave else { return }
        let name = draftName.trimmingCharacters(in: .whitespaces)
        Task { await store.rename(to: name) }
    }
}

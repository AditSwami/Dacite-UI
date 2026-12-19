//
//  ProfileView.swift
//  Dacite-UI
//
//  The Profile tab: photo and username, stats, account, settings, sign out.
//  Display only: UserStore owns the account, ProfileStore the photo, stats and settings.
//

import SwiftUI

struct ProfileView: View {
    @Environment(UserStore.self) private var store
    @Environment(ProfileStore.self) private var profile
    @State private var confirmingSignOut = false

    var body: some View {
        NavigationStack {
            List {
                if let user = store.user {
                    Section { ProfileHeader(user: user) }
                        .listRowBackground(Color.clear)

                    Section {
                        HStack(spacing: 12) {
                            StatTile(value: profile.stats.goalsCompleted, label: "Goals completed")
                            StatTile(value: profile.stats.tasksCompleted, label: "Tasks completed")
                        }
                    }
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())

                    Section("Account") {
                        NavigationLink { ChangeUsernameView() } label: {
                            LabeledContent { Text(user.username) } label: { Label("Username", systemImage: "person") }
                        }
                        NavigationLink { ChangePasswordView() } label: {
                            Label("Password", systemImage: "key")
                        }
                    }
                    .daciteRows()
                }

                ProfileSettingsSection()

                Section {
                    Button("Sign Out", role: .destructive) { confirmingSignOut = true }
                        .confirmationDialog("Sign out of Dacite?", isPresented: $confirmingSignOut, titleVisibility: .visible) {
                            Button("Sign Out", role: .destructive) { store.signOut() }
                        }
                }
                .daciteRows()
            }
            .daciteListStyle()
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

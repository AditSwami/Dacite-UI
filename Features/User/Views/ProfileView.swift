//
//  ProfileView.swift
//  Dacite-UI
//
//  The Profile tab: photo and username, stats, tasks per week, account, settings, sign out.
//  Display only: UserStore owns the account and stats, UserPreferencesStore the photo and settings.
//

import SwiftUI

struct ProfileView: View {
    @Environment(UserStore.self) private var store
    @Environment(SessionCoordinator.self) private var session
    @Environment(UserPreferencesStore.self) private var preferences
    @State private var confirmingSignOut = false

    var body: some View {
        NavigationStack {
            List {
                if let user = store.user {
                    Section { UserHeader(user: user) }
                        .listRowBackground(Color.clear)

                    Section { UserStatsRow() }
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())

                    Section("Tasks per week") {
                        TrendCard()
                            .listRowInsets(.init(top: 16, leading: 16, bottom: 16, trailing: 16))
                    }
                    .daciteRows()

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

                SettingsSection()

                Section {
                    Button("Sign Out", role: .destructive) { confirmingSignOut = true }
                        .confirmationDialog("Sign out of Dacite?", isPresented: $confirmingSignOut, titleVisibility: .visible) {
                            Button("Sign Out", role: .destructive) { session.signOut() }
                        }
                }
                .daciteRows()
            }
            .daciteListStyle()
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .refreshable { await session.reloadProfile() }
            .task { await preferences.loadReminder() }
            .task { await store.loadStats() }
        }
    }
}

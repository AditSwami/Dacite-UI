//
//  RootView.swift
//  Dacite-UI
//
//  The sign-in page when there's no user, the app's tabs when there is one.
//  Also tells UserPreferencesStore whose photo to show.
//

import SwiftUI

struct RootView: View {
    @Environment(UserStore.self) private var userStore
    @Environment(UserPreferencesStore.self) private var preferences

    var body: some View {
        ZStack {
            if userStore.user != nil {
                MainTabView()
                    .transition(.opacity)
            } else {
                AuthView()
                    .transition(.opacity)
            }
        }
        .animation(.smooth, value: userStore.user == nil)
        // The profile photo belongs to the signed-in user: dropped on sign-out.
        .onChange(of: userStore.user?.username, initial: true) { old, new in
            preferences.userChanged(from: old, to: new)
        }
    }
}

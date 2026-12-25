//
//  RootView.swift
//  Dacite-UI
//
//  The launch screen while the saved session is checked, then the app's tabs or the sign-in page.
//  Also tells UserPreferencesStore whose photo to show.
//

import SwiftUI

struct RootView: View {
    @Environment(UserStore.self) private var userStore
    @Environment(UserPreferencesStore.self) private var preferences

    var body: some View {
        ZStack {
            if userStore.isRestoring {
                LaunchView()
                    .transition(.opacity)
            } else if userStore.user != nil {
                MainTabView()
                    .transition(.opacity)
            } else {
                AuthView()
                    .transition(.opacity)
            }
        }
        .animation(.bouncy, value: userStore.user == nil)
        .animation(.bouncy, value: userStore.isRestoring)
        // The profile photo belongs to the signed-in user: dropped on sign-out.
        .onChange(of: userStore.user?.username, initial: true) { old, new in
            preferences.userChanged(from: old, to: new)
        }
    }
}

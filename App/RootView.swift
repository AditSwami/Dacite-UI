//
//  RootView.swift
//  Dacite-UI
//
//  The sign-in page when there's no user, the app's tabs when there is one.
//  Also tells ProfileStore whose photo to show.
//

import SwiftUI

struct RootView: View {
    @Environment(UserStore.self) private var userStore
    @Environment(ProfileStore.self) private var profile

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
        // The profile photo belongs to a username: load it on sign-in, carry it over on rename.
        .onChange(of: userStore.user?.username, initial: true) { old, new in
            profile.userChanged(from: old, to: new)
        }
    }
}

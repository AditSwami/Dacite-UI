//
//  RootView.swift
//  Dacite-UI
//
//  The launch screen while the saved session is checked, then the app's tabs or the sign-in page.
//  Also tells UserPreferencesStore whose photo to show, and sends tasks that could still be undone when the app is left.
//

import SwiftUI

struct RootView: View {
    @Environment(UserStore.self) private var userStore
    @Environment(UserPreferencesStore.self) private var preferences
    @Environment(ContributionStore.self) private var contributions
    @Environment(TaskStore.self) private var tasks
    @Environment(\.scenePhase) private var scenePhase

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
        // The profile photo and Review's weeks belong to the signed-in user: dropped on sign-out.
        // Here, not in `SessionCoordinator.signOut`, so a sign-out after a 401 is covered too.
        .onChange(of: userStore.user?.username, initial: true) { old, new in
            preferences.userChanged(from: old, to: new)
            if new == nil { contributions.resetReview() }
        }
        // Asks iOS for a moment longer, so the requests finish before the app is paused.
        .onChange(of: scenePhase) { _, phase in
            guard phase == .background, !tasks.removed.isEmpty else { return }
            let id = UIApplication.shared.beginBackgroundTask()
            Task {
                await tasks.finishRemovals()
                UIApplication.shared.endBackgroundTask(id)
            }
        }
    }
}

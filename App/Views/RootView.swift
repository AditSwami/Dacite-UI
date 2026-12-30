//
//  RootView.swift
//  Dacite-UI
//
//  The launch screen while the saved session is checked, then the app's tabs or the sign-in page.
//  Also sends tasks that could still be undone when the app is left.
//

import SwiftUI

struct RootView: View {
    @Environment(UserStore.self) private var userStore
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

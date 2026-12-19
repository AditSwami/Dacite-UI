//
//  MyApp.swift
//  Dacite-UI
//
//  The composition root: builds every store once and hands them to all screens
//  through the environment. To add a feature's store, create it here and inject it below.
//

import SwiftUI

@main struct MyApp: App {
    @State private var router = AppRouter()
    @State private var userStore: UserStore
    @State private var contributionStore: ContributionStore
    // Goals, tasks and inbox start empty until their endpoints are wired up.
    @State private var goalStore = GoalStore(goals: [])
    @State private var taskStore = TaskStore(focus: [])
    @State private var preferencesStore = UserPreferencesStore()
    @State private var inboxStore = InboxStore(items: [], plannedDueDates: [], goalNames: [])

    /// TokenStore → APIClient → each feature's repository → its store. One client for every feature.
    init() {
        let session = TokenStore()
        let client = APIClient(baseURL: Config.apiBaseURL, tokenProvider: { session.token })
        _userStore = State(initialValue: UserStore(repo: UserRepository(client: client), session: session))
        _contributionStore = State(initialValue: ContributionStore(repo: ContributionRepository(client: client)))
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(router)
                .environment(userStore)
                .environment(goalStore)
                .environment(taskStore)
                .environment(contributionStore)
                .environment(preferencesStore)
                .environment(inboxStore)
                .preferredColorScheme(.dark)
                .tint(Theme.accent)
        }
    }
}

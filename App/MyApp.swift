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
    @State private var goalStore: GoalStore
    @State private var taskStore: TaskStore
    // Inbox starts empty until its endpoint is wired up.
    @State private var preferencesStore = UserPreferencesStore()
    @State private var inboxStore = InboxStore(items: [], plannedDueDates: [], goalNames: [])
    @State private var reviewStore = ReviewStore()
    @State private var session: SessionCoordinator

    /// TokenStore → APIClient → each feature's repository → its store. One client for every feature.
    init() {
        let tokens = TokenStore()
        let client = APIClient(baseURL: Config.apiBaseURL, tokenProvider: { tokens.token })
        let users = UserStore(repo: UserRepository(client: client), session: tokens)
        let contributions = ContributionStore(repo: ContributionRepository(client: client))
        let goals = GoalStore(repo: GoalRepository(client: client))
        let tasks = TaskStore(repo: TaskRepository(client: client))
        _userStore = State(initialValue: users)
        _contributionStore = State(initialValue: contributions)
        _goalStore = State(initialValue: goals)
        _taskStore = State(initialValue: tasks)
        // Sign-in and sign-out touch several features, so they go through one coordinator.
        _session = State(initialValue: SessionCoordinator(users: users, goals: goals,
                                                          tasks: tasks, contributions: contributions))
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
                .environment(reviewStore)
                .environment(session)
                .preferredColorScheme(.dark)
                .tint(Theme.accent)
        }
    }
}

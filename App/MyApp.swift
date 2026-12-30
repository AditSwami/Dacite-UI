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
    @State private var preferencesStore: UserPreferencesStore
    @State private var inboxStore: InboxStore
    @State private var session: SessionCoordinator

    /// TokenStore → APIClient → each feature's repository → its store. One client for every feature.
    init() {
        let tokens = TokenStore()
        let client = APIClient(baseURL: Config.apiBaseURL, tokens: tokens)
        let userRepo = UserRepository(client: client)
        let users = UserStore(repo: userRepo, session: tokens)
        let preferences = UserPreferencesStore(repo: userRepo)
        let contributions = ContributionStore(repo: ContributionRepository(client: client))
        let goals = GoalStore(repo: GoalRepository(client: client))
        let tasks = TaskStore(repo: TaskRepository(client: client))
        let inbox = InboxStore(repo: InboxRepository(client: client))
        _userStore = State(initialValue: users)
        _contributionStore = State(initialValue: contributions)
        _goalStore = State(initialValue: goals)
        _taskStore = State(initialValue: tasks)
        _inboxStore = State(initialValue: inbox)
        _preferencesStore = State(initialValue: preferences)
        // Sign-in and sign-out touch several features, so they go through one coordinator.
        _session = State(initialValue: SessionCoordinator(users: users, goals: goals,
                                                          tasks: tasks, contributions: contributions,
                                                          inbox: inbox, preferences: preferences))
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .task {
                    await session.launch()
                }
                .environment(router)
                .environment(userStore)
                .environment(goalStore)
                .environment(taskStore)
                .environment(contributionStore)
                .environment(preferencesStore)
                .environment(inboxStore)
                .environment(session)
                .preferredColorScheme(.dark)
                .tint(Theme.accent)
        }
    }
}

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
    @State private var userStore = MyApp.makeUserStore()
    @State private var todayStore = TodayStore(goals: TodaySampleData.goals, focus: TodaySampleData.focus)
    @State private var contributionStore = ContributionStore(goals: TodaySampleData.goals)
    @State private var profileStore = ProfileStore(goals: TodaySampleData.goals)
    @State private var inboxStore = InboxStore(items: InboxSampleData.items,
                                               plannedDueDates: TodaySampleData.focus.map(\.due))

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(router)
                .environment(userStore)
                .environment(todayStore)
                .environment(contributionStore)
                .environment(profileStore)
                .environment(inboxStore)
                .preferredColorScheme(.dark)
                .tint(Theme.accent)
        }
    }

    /// TokenStore → APIClient → UserRepository → UserStore.
    private static func makeUserStore() -> UserStore {
        let session = TokenStore()
        let client = APIClient(baseURL: Config.apiBaseURL, tokenProvider: { session.token })
        return UserStore(repo: UserRepository(client: client), session: session)
    }
}

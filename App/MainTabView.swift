//
//  MainTabView.swift
//  Dacite-UI
//
//  The four tabs. AppRouter holds the selected tab so any screen can switch it.
//

import SwiftUI

struct MainTabView: View {
    @Environment(AppRouter.self) private var router
    @Environment(InboxStore.self) private var inbox

    var body: some View {
        @Bindable var router = router
        TabView(selection: $router.tab) {
            Tab("Today", systemImage: "scope", value: .today) {
                TodayView()
            }
            Tab("Inbox", systemImage: "arrow.triangle.merge", value: .inbox) {
                InboxView()
            }
            .badge(inbox.visible.count)
            Tab("Review", systemImage: "chart.line.uptrend.xyaxis", value: .review) {
                NavigationStack { PlaceholderScreen(title: "Weekly Review", systemImage: "chart.line.uptrend.xyaxis") }
            }
            Tab("Profile", systemImage: "person.crop.circle", value: AppTab.profile) {
                ProfileView()
            }
        }
    }
}

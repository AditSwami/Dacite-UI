//
//  MainTabView.swift
//  Dacite-UI
//
//  The four tabs, shown as icons only. AppRouter holds the selected tab so any screen can switch it.
//

import SwiftUI

struct MainTabView: View {
    @Environment(AppRouter.self) private var router
    @Environment(InboxStore.self) private var inbox

    var body: some View {
        @Bindable var router = router
        TabView(selection: $router.tab) {
            Tab(value: AppTab.today) {
                TodayView()
            } label: {
                Image(systemName: "house").accessibilityLabel("Today")
            }
            Tab(value: AppTab.inbox) {
                InboxView()
            } label: {
                Image(systemName: "tray").accessibilityLabel("Inbox")
            }
            .badge(inbox.visible.count)
            Tab(value: AppTab.review) {
                ReviewView()
            } label: {
                Image(systemName: "clock.arrow.trianglehead.clockwise.rotate.90.path.dotted").accessibilityLabel("Review")
            }
            Tab(value: AppTab.profile) {
                ProfileView()
            } label: {
                Image(systemName: "person.crop.circle").accessibilityLabel("Profile")
            }
        }
    }
}

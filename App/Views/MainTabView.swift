//
//  MainTabView.swift
//  Dacite-UI
//
//  The four tabs, shown as icons only; Profile's is the user's photo once they have one.
//  AppRouter holds the selected tab so any screen can switch it.
//

import SwiftUI

struct MainTabView: View {
    @Environment(AppRouter.self) private var router
    @Environment(InboxStore.self) private var inbox
    @Environment(UserPreferencesStore.self) private var preferences
    /// The photo drawn as a tab icon, redrawn only when the photo changes.
    @State private var photoIcon: UIImage?
    private let iconSize: CGFloat = 28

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
                if let photoIcon {
                    Image(uiImage: photoIcon).accessibilityLabel("Profile")
                } else {
                    Image(systemName: "person.crop.circle").accessibilityLabel("Profile")
                }
            }
        }
        .onChange(of: preferences.photo, initial: true) { _, photo in
            photoIcon = photo.flatMap(UIImage.init(data:))?.circularIcon(diameter: iconSize)
        }
    }
}

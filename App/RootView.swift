import SwiftUI

/// Decides what's on screen from UserStore alone: the sign-in page when there's no user,
/// the app's tabs when there is one.
struct RootView: View {
    @Environment(UserStore.self) private var userStore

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
    }
}

struct MainTabView: View {
    var body: some View {
        TabView {
            Tab("Today", systemImage: "scope") {
                HomeView()
            }
            Tab("Inbox", systemImage: "arrow.triangle.merge") {
                NavigationStack { PlaceholderScreen(title: "Inbox", systemImage: "arrow.triangle.merge") }
            }
            .badge(HomeSampleData.inboxCount)
            Tab("Review", systemImage: "chart.line.uptrend.xyaxis") {
                NavigationStack { PlaceholderScreen(title: "Weekly Review", systemImage: "chart.line.uptrend.xyaxis") }
            }
            Tab("Profile", systemImage: "person.crop.circle") {
                ProfileView()
            }
        }
    }
}

import SwiftUI

@main struct MyApp: App {
    // The app owns the stores; every screen gets them from the environment.
    @State private var userStore = MyApp.makeUserStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(userStore)
                .preferredColorScheme(.dark)
                .tint(Theme.accent)
        }
    }

    /// Wires the layers together: TokenStore → APIClient → UserRepository → UserStore.
    private static func makeUserStore() -> UserStore {
        let session = TokenStore()
        let client = APIClient(baseURL: Config.apiBaseURL, tokenProvider: { session.token })
        return UserStore(repo: UserRepository(client: client), session: session)
    }
}

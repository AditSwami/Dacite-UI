//
//  AppRouter.swift
//  Dacite-UI
//
//  Which tab is showing. Any screen can switch tabs through it (e.g. Today → Inbox).
//

import Observation

enum AppTab: Hashable {
    case today, inbox, review, profile
}

@Observable @MainActor
final class AppRouter {
    var tab: AppTab = .today
}

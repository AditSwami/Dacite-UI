//
//  AppRouter.swift
//  Dacite-UI
//
//  Which tab is showing. Any screen can switch tabs through it (e.g. Today → Inbox).
//

import Observation

@Observable @MainActor
final class AppRouter {
    var tab: AppTab = .today
}
